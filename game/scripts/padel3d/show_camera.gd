extends RefCounted
## The cameras outside play: three slow views behind the title, the move in before a match, and the
## three that watch a replay. The numbers are fitted to recorded poses of the browser game
## (build/padel3d-ref/practice). Court metres, the player's end at +z.

const TITLE_VIEWS: Array[StringName] = [&"player", &"sideline", &"club"]
const INTRO_SECONDS := 3.4
## A match opens on the rivals up close, so a player sees who they are, and ends the same way on the winners.
const MEET := 1.3
const PAIR_Z := 5.2
const INTRO_FROM := Vector3(3.75, 1.04, 11.35)
const INTRO_LOOK := Vector3(-0.382, -0.015, -0.924)
const INTRO_TO := Vector3(0.95, 4.49, 15.54)
const INTRO_LOOK_TO := Vector3(-0.07, -0.297, -0.952)

var fov := 43.8

var _ball := Vector3.ZERO
var _aim := Vector3.ZERO
var _fresh := true


func title(view: StringName, t: float) -> Transform3D:
	var turn := 0.13 * t
	match view:
		&"sideline":
			# Just inside the side wall, so no post of it stands in the picture.
			fov = 38.0
			return _look(Vector3(-4.93 + 0.03 * cos(turn), 2.02, -6.12), Vector3(0.934, -0.126, -0.334))
		&"club":
			fov = 47.0
			return _look(Vector3(4.46 + 0.1 * sin(turn), 8.05 + 0.07 * sin(turn), 14.45), Vector3(-0.402, -0.424, -0.812))
	fov = 37.0
	var eye := Vector3(1.135 + 0.107 * sin(turn), 1.4905 + 0.0485 * cos(turn), 11.191 + 0.111 * cos(turn))
	return _look(eye, Vector3(0.27, 1.3, 4.66) - eye)


## `t` seconds into the introduction; `end` is the end your pair stands at.
func intro(t: float, end: float) -> Transform3D:
	if t < MEET:
		return portrait(t, -end, 0.42)
	var k := smoothstep(0.0, 1.0, clampf((t - MEET) / (INTRO_SECONDS - MEET), 0.0, 1.0))
	fov = lerpf(33.0, 42.0, k)
	var eye := INTRO_FROM.lerp(INTRO_TO, k)
	var look := INTRO_LOOK.slerp(INTRO_LOOK_TO.normalized(), k) if k > 0.0 else INTRO_LOOK
	return _look(eye * Vector3(end, 1.0, end), look * Vector3(end, 1.0, end))


## Two players side by side at `end`, from the waist up; the camera slides a little along them. `aside`
## (m) moves them right in the picture, clear of the introduction's card.
func portrait(t: float, end: float, aside := 0.0) -> Transform3D:
	fov = 32.0
	var eye := Vector3(0.75 - 0.35 * t, 1.42, (PAIR_Z - 3.7) * end)
	return _look(eye, Vector3(aside * end, 1.27, PAIR_Z * end) - eye)


## Where player `i` of a pair stands for its portrait.
static func portrait_spot(i: int, end: float) -> Vector3:
	return Vector3(0.52 if i % 2 == 0 else -0.52, 0.0, PAIR_Z * end)


## A replay starts, jumps or changes its camera.
func cut() -> void:
	_fresh = true


## `part` of the replay shown (0..1). View 0 and 1 travel along the two long sides, 2 sits behind.
static func is_travelling_replay(view: int) -> bool:
	return view == 0 or view == 1


func replay(view: int, part: float, ball: Vector3, dt: float) -> Transform3D:
	if _fresh:
		_ball = ball
		_aim = ball
		_fresh = false
	_ball = _ball.lerp(ball, 1.0 - exp(-7.0 * dt))
	_aim = _aim.lerp(ball, 1.0 - exp(-5.0 * dt))
	if view == 2:
		fov = 42.0
		return _look(Vector3(1.1, 5.4, 15.9), Vector3(0.25 * _aim.x, 0.4 + 0.15 * _aim.y, 0.3 + 0.05 * _aim.z) - Vector3(1.1, 5.4, 15.9))
	fov = 46.0
	var eye := Vector3(6.15 + 0.37 * sin(PI * part), 1.7 + 1.4 * part, 3.3 + 0.55 * _ball.z - 3.7 * part)
	if view == 1:
		eye.x = -eye.x
	return _look(eye, _aim - eye)


static func _look(eye: Vector3, dir: Vector3) -> Transform3D:
	return Transform3D(Basis.looking_at(dir), eye)
