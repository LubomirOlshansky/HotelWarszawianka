extends RefCounted
## "Padel na Desce": the rules, the ball and the four players of the arcade padel match at WTS
## DESKA (padel_match.gd draws it; docs/design/padel.md, F's ask 2026-11-08). No nodes, no drawing:
## the view calls `step(dt)` every frame and drains `events`; the check (check_padel.gd) drives it
## headless with the human on autopilot.
##
## The court: x along its length 0..20 m (the net at 10; our pair, you and the friend, on x < 10),
## y across it 0..10 m (0 is the side nearest the camera), z up. Glass back walls 3 m high with the
## mesh on top to 4 m, the sides glass for 2 m at each end and mesh between, all walls play: the
## ball off the glass is part of the game. Over the 4 m fence it is out.
##
## The rules, padel's, a little simplified: a shot must cross the net and bounce once on the other
## side before it touches a wall there (else the hitter loses the point); after that bounce it may
## come off any wall, and a second bounce, or a ball over the fence, wins it for the hitter. You
## may volley (before the bounce) except the serve. Scoring 0/15/30/40 with the golden point (at
## 40:40 the next point takes the game), two games win the match. Serves are automatic and safe:
## the AI's after SERVE_WAIT s, yours on a tap (or after HUMAN_SERVE_WAIT s).
##
## The shots: UDERZ (a drive, a volley at the net, or a jumping SMASH when the ball is high) and
## LOB. A shot's quality 0..1 is the timing: how close the ball is to the racket's sweet spot when
## it is hit. A bad one scatters: long into the glass, wide into the side wall, low into the net.
## The AI reads the ball by simulating it ahead (`_plan`) and, by its skill and the incoming shot's
## pressure, sometimes misjudges it.

const Power := preload("res://scripts/padel_power.gd")

const LEN := 20.0
const WID := 10.0
const NET_X := 10.0
const NET_H := 0.92
const GLASS_H := 3.0
const WALL_H := 4.0
const SIDE_GLASS := 2.0
const G := 9.0
const R := 0.04
const FLOOR_E := 0.72
const FLOOR_F := 0.85
const GLASS_E := 0.58
const MESH_E := 0.32
const DRAG := 0.05
const SUB := 2
## Reach: horizontal metres from the player's middle; the highest normal contact; with a jump.
const REACH := 1.3
const LUNGE := 0.35
const REACH_H := 2.2
const JUMP_H := 3.2
## The human's swing: a tap opens a window this long in which the first reachable ball is hit.
const SWING_S := 0.34
const SWING_COOL := 0.2
## The racket's sweet spot height (m) for the quality.
const SWEET_Z := 1.05
const SERVE_WAIT := 1.2
const HUMAN_SERVE_WAIT := 2.5
const POINT_PAUSE := 1.3
const GAME_PAUSE := 2.2
const GAMES_TO_WIN := 2
const POINTS_TO_GAME := 4
## A rally never runs longer than this (s); a stuck ball goes to the side that hit it last. The
## check fails if it ever happens.
const RALLY_MAX := 40.0
## The stick, not touched this long (s), hands the human back to the auto-run.
const STICK_HOLD := 0.7
## The stick moves your player past this deflection (`steering`); under it the auto-run runs you.
const STICK_DEAD := 0.2
## The committed swing (docs/design/critique-padel.md 3.1): a tap books the best contact the ball's
## flight offers; the ideal tap is LEAD s before it. |tap error| up to CLEAN_S is CZYSTO (q 1.0),
## GOOD_S 0.8, OK_S 0.6, worse 0.4. A contact further than COMMIT_MAX ahead is not booked (a whiff).
const LEAD := 0.14
const CLEAN_S := 0.06
const GOOD_S := 0.12
const OK_S := 0.2
const COMMIT_MAX := 0.55
const SCAN_S := 1.3
## A hit that was not booked (a tap with no contact ahead; the old first-frame-in-reach hit) is poor.
const RIM_Q := 0.4
## The decider (1:1 in games) is short: first to three points, the golden point at 2:2.
const DECIDER_POINTS := 3
## The warm-up before the first match (padel_match.gd's how-to): Prezes feeds slow balls to your lane
## until you have hit WARM_BALLS (or WARM_MAX s pass), nothing counts, then the match starts at 0:0.
const WARM_BALLS := 3
const WARM_MAX := 25.0
const WARM_PAUSE := 0.8
## A clean ball is harder to read: the pressure grows with the hit's quality above 0.45 (a tap on the ring wins points, a flail doesn't).
const QDIFF := 0.0
## The least chance a rival (not your pair's AI) reads a ball: a hard one still gets returned this often.
const OK_MIN := 0.88
## How well your own shots find the open spot (0..1; the AI's drives use 1): you pick when, the court picks where.
const HUMAN_SPREAD := 0.4
## The rivals (Prezes, Pan Zbyszek): skill and speed (m/s).
const RIVAL_SKILL := [0.82, 0.86]
const RIVAL_SPEED := [4.9, 5.0]
## The PETARDA (padel_power.gd): the strokes that can be one, what it takes off the receiver's chance, and
## the least chance a rival still has to read it.
const HOT_SHOTS: Array[int] = [Shot.DRIVE, Shot.SMASH, Shot.VOLLEY]
const HOT_PRESSURE := 0.34
const HOT_OK_MIN := 0.5
## A pixel match has about twice the hits a point of a 3D one, so each fills half as much of the bar.
const HOT_GAIN := 0.5
const CALLS := ["0", "15", "30", "40"]

enum Shot { DRIVE, LOB, SMASH, VOLLEY, SERVE, BANDEJA }
enum Phase { SERVE, PLAY, POINT, GAME, OVER }

## Shot names [pl, en] for the callouts.
const SHOT_NAMES := [["DRIVE", "DRIVE"], ["LOB", "LOB"], ["SMECZ!", "SMASH!"], ["WOLEJ", "VOLLEY"], ["SERWIS", "SERVE"], ["BANDEJA", "BANDEJA"]]
## How far a poor shot scatters (m at quality 0), per Shot.
const SCATTER := [2.0, 1.5, 2.3, 1.7, 0.4, 1.2]
## How hard each shot is to return at quality 1 (taken off the receiver's chance).
const PRESSURE := [0.1, 0.03, 0.42, 0.18, 0.0, 0.12]
## The floor's bounce per shot (the spin): a sliced drive or volley skids low, a lob sits up.
const BOUNCE := [0.64, 0.76, 0.7, 0.6, 0.66, 0.58]
## The pair's lines, metres from the net: up at the net after an attack, back by the glass to defend.
const NET_LINE := 2.9
const BACK_LINE := 7.6
## How long (s) a player takes to read a new ball before moving.
const REACT := 0.16


## The ball's flight: position and velocity; `step` moves it one sub-step and says what it hit.
class BallState:
	var p := Vector3.ZERO
	var v := Vector3.ZERO
	## The floor's bounce for this shot (its spin; BOUNCE).
	var e := FLOOR_E

	func copy() -> BallState:
		var b := BallState.new()
		b.p = p
		b.v = v
		b.e = e
		return b

	## One sub-step of `h` s. Returns what happened: "" or one of "net", "cross", "floor",
	## "glass", "mesh", "out" (the first that did).
	func step(h: float) -> String:
		var prev := p
		v.z -= G * h
		v *= 1.0 - DRAG * h
		p += v * h
		var ev := ""
		# The net: a ball crossing x = 10 below the tape drops dead on the hitter's side.
		if (prev.x - NET_X) * (p.x - NET_X) < 0.0 and p.y > -0.2 and p.y < WID + 0.2:
			if p.z < NET_H:
				p.x = NET_X - signf(v.x) * 0.06
				v = Vector3(-v.x * 0.12, v.y * 0.35, minf(v.z, 0.0) * 0.3)
				return "net"
			ev = "cross"
		if p.z < R:
			p.z = R
			if v.z < 0.0:
				var impact := -v.z
				v.z = impact * e
				v.x *= FLOOR_F
				v.y *= FLOOR_F
				if impact > 0.7:
					return "floor"
				# Rolling: the ball stays on the floor.
				v.z = 0.0
				v.x *= 0.97
				v.y *= 0.97
		if p.x < 0.0 or p.x > LEN:
			if p.z > WALL_H:
				return "out"
			p.x = clampf(p.x, 0.0, LEN)
			var glass := p.z < GLASS_H
			v.x = -v.x * (GLASS_E if glass else MESH_E)
			v.y *= 0.9
			return "glass" if glass else "mesh"
		if p.y < 0.0 or p.y > WID:
			var end := p.x < SIDE_GLASS or p.x > LEN - SIDE_GLASS
			var top := WALL_H if end else GLASS_H
			if p.z > top:
				return "out"
			p.y = clampf(p.y, 0.0, WID)
			var g2 := end and p.z < GLASS_H
			v.y = -v.y * (GLASS_E if g2 else MESH_E)
			v.x *= 0.9
			return "glass" if g2 else "mesh"
		return ev


class Player:
	var team := 0
	var idx := 0
	var name := ""
	var pos := Vector2.ZERO
	var vel := Vector2.ZERO
	var target := Vector2.ZERO
	var speed := 4.5
	var skill := 0.7
	var human := false
	## Seconds since the swing began; < 0: not swinging.
	var swing := -1.0
	var swing_shot := Shot.DRIVE
	var cool := 0.0
	var jump := 0.0
	var jump_v := 0.0
	## Planned: the ball is to be taken at `plan_p` at sim time `plan_t`; false: misjudged.
	var planned := false
	var will_reach := true
	## A misread ball that is still reached: the contact is poor (into the net, long, wide).
	var botch := false
	var last_d := 99.0
	## Seconds left before moving to a new plan (reading the ball).
	var react := 0.0
	var plan_p := Vector3.ZERO
	var plan_t := 0.0
	## Sim time of the last hit (the racket smear), its quality.
	var hit_at := -10.0
	var hit_q := 0.0
	var run := 0.0
	## A booked contact (sim time, -1 none), and the tap's error: + early, - late (s).
	var commit_at := -1.0
	var commit_err := 0.0


var players: Array[Player] = []
var ball := BallState.new()
var live := false
var held := true
var last_team := -1
var crossed := false
var bounces := 0
var serve_ball := false
var last_shot := Shot.SERVE
var last_q := 0.0
var server := 0
var points := [0, 0]
var games := [0, 0]
var phase := Phase.SERVE
var phase_t := 0.0
var time := 0.0
var rally_hits := 0
var point_team := -1
var reason := ""
## [kind, {data}] since the view last drained it: "hit", "bounce", "glass", "mesh", "net", "point",
## "game", "match", "serve_ready", "whiff".
var events: Array = []
var rng := RandomNumberGenerator.new()
## The human plays itself (the check, the shots, Autopilot).
var auto_human := false
## The stick, in court axes (x along, y away from the camera), -1..1, from the view.
var stick := Vector2.ZERO
var _stick_idle := 99.0
## The human's serve is waiting for a tap.
var serve_tap := false
var stalls := 0
var stats := {"hits": 0, "smashes": 0, "glass": 0, "rallies": 0, "longest": 0, "perfect": 0, "your_hits": 0,
		"pair_hits": 0, "clean": 0, "points": 0, "petardas": 0}
## Your best contact for the ball coming (sim time, -1 none): the ring closes at `cue_at - LEAD`.
var cue_at := -1.0
var cue_p := Vector3.ZERO
## The power bar of each pair, 0..1 (padel_power.gd); the ball in play is a PETARDA; it has come off the
## glass on the side that is to play it. `power_on` false: plain padel (Kuba's warm-up, the check's fixtures).
var power_on := true
var bars := [0.0, 0.0]
var petarda := false
var off_glass := false
## You asked for a PETARDA on the next hard shot.
var armed := false
## How the rivals like to play (padel_pairs.gd `px`), empty: evenly.
var taste := {}
## Extra fields for the next "hit" event (the human's tap: err, clean, aimed).
var _hit_extra := {}
## The human's tap error for the hit being made (the aim leans on it); NAN: not a booked tap.
var _aim_err := NAN
var _human_hitter := false
## The warm-up is on; the balls you still have to hit in it; its clock.
var warm_on := false
var warm_left := 0
var warm_t := 0.0


## Four players: you and `partner` (team 0) against `rivals` (team 1). `seed` fixes the AI's dice.
func setup(seed: int, partner: String, rivals: Array, warm := false) -> void:
	rng.seed = seed
	players.clear()
	var names := ["Ty", partner, String(rivals[0]), String(rivals[1])]
	var skills := [0.75, 0.7, RIVAL_SKILL[0], RIVAL_SKILL[1]]
	var speeds := [5.4, 4.7, RIVAL_SPEED[0], RIVAL_SPEED[1]]
	for i in 4:
		var pl := Player.new()
		pl.idx = i
		pl.team = 0 if i < 2 else 1
		pl.name = names[i]
		pl.skill = skills[i]
		pl.speed = speeds[i]
		pl.human = i == 0
		players.append(pl)
	bars = [0.0, 0.0]
	armed = false
	points = [0, 0]
	games = [0, 0]
	warm_on = warm and not auto_human
	warm_left = WARM_BALLS if warm_on else 0
	warm_t = 0.0
	start_point()


## The warm-up is over (enough balls, the time, or SKIP): the match starts at 0:0 with fresh stats.
func end_warmup() -> void:
	if not warm_on:
		return
	warm_on = false
	warm_left = 0
	points = [0, 0]
	games = [0, 0]
	for k: String in stats:
		stats[k] = 0
	bars = [0.0, 0.0]
	armed = false
	events.append(["warm_done", {}])
	start_point()


## Astra hunt A14: a match brought back after the app was closed starts at the games it had (a
## serve boundary, no warm-up): `g` [ours, theirs], each under the two that win.
func resume_at(g: Array) -> void:
	warm_on = false
	warm_left = 0
	points = [0, 0]
	games = [clampi(int(g[0]), 0, 1), clampi(int(g[1]), 0, 1)]
	start_point()


func warming() -> bool:
	return warm_on


## The serving player this game: the teams take turns by game, each team's two players by turns.
func server_index() -> int:
	var g: int = games[0] + games[1]
	var team := g % 2
	var who := (g / 2) % 2
	return team * 2 + who


func side_of(x: float) -> int:
	return 0 if x < NET_X else 1


## The scoreboard call for `team`'s points this game: "0" "15" "30" "40".
func call_of(team: int) -> String:
	return CALLS[mini(int(points[team]), 3)]


## The score after the point just played, for the log (PT-75): the point that takes a game says
## so, with the games as they will stand, since `_game` adds it only after the point's pause and
## the scoreboard calls stop at 40.
func score_text() -> String:
	for team in 2:
		if int(points[team]) >= points_needed():
			var g := [int(games[0]), int(games[1])]
			g[team] += 1
			return "game %s, games %s" % ["us" if team == 0 else "them", g]
	return "%s:%s, games %s" % [call_of(0), call_of(1), games]


## Points a game takes: four, in the decider (games 1:1) three.
func points_needed() -> int:
	return DECIDER_POINTS if int(games[0]) == 1 and int(games[1]) == 1 else POINTS_TO_GAME


func golden() -> bool:
	var n := points_needed() - 1
	return int(points[0]) == n and int(points[1]) == n


func start_point() -> void:
	server = 2 if warm_on else server_index()
	var s := players[server]
	var dir := 1.0 if s.team == 0 else -1.0
	var lane := 2.6 if (int(points[0]) + int(points[1])) % 2 == 0 else 7.4
	for pl in players:
		pl.swing = -1.0
		pl.cool = 0.0
		pl.jump = 0.0
		pl.jump_v = 0.0
		pl.planned = false
		pl.vel = Vector2.ZERO
	var other := players[server ^ 1]
	s.pos = Vector2(NET_X - dir * 9.0, lane)
	other.pos = Vector2(NET_X - dir * 3.2, WID - lane)
	var rx := 1 - s.team
	var receiver := players[rx * 2 + (0 if s.idx % 2 == 0 else 1)]
	var rp := players[(rx * 2 + (0 if s.idx % 2 == 0 else 1)) ^ 1]
	receiver.pos = Vector2(NET_X + dir * 8.6, WID - lane)
	rp.pos = Vector2(NET_X + dir * 6.0, lane)
	for pl in players:
		pl.target = pl.pos
	held = true
	live = false
	serve_ball = false
	last_team = -1
	bounces = 0
	crossed = false
	petarda = false
	off_glass = false
	rally_hits = 0
	ball.p = Vector3(s.pos.x + dir * 0.4, s.pos.y, 0.9)
	ball.v = Vector3.ZERO
	phase = Phase.SERVE
	phase_t = 0.0
	serve_tap = s.human and not auto_human
	events.append(["serve_ready", {"server": server}])


## The view's HIT / LOB buttons: a swing (or the serve when it's yours).
func press(shot: int) -> void:
	var me := players[0]
	if phase == Phase.SERVE and held and server == 0:
		_serve()
		return
	if phase != Phase.PLAY or me.cool > 0.0 or me.swing >= 0.0:
		return
	me.swing = 0.0
	me.swing_shot = shot
	me.commit_at = -1.0
	if auto_human:
		return
	# Book the best contact: the tap's timing against the ring (the ideal tap is LEAD s before it).
	_update_cue()
	if cue_at < 0.0:
		return
	var at := maxf(cue_at, time)
	if at - time > COMMIT_MAX:
		return
	me.commit_at = at
	me.commit_err = (cue_at - LEAD) - time


## The flame button: with a full bar the next hard shot is a PETARDA; a second tap takes it back.
func arm() -> void:
	armed = not armed and flame_ready()


func flame_ready() -> bool:
	return power_on and not warm_on and Power.ready(float(bars[0]))


func step(dt: float) -> void:
	time += dt
	phase_t += dt
	if warm_on:
		warm_t += dt
	_stick_idle = 0.0 if stick.length() > 0.15 else _stick_idle + dt
	match phase:
		Phase.SERVE:
			var s := players[server]
			var dir := 1.0 if s.team == 0 else -1.0
			ball.p = Vector3(s.pos.x + dir * 0.4, s.pos.y, 0.9 + absf(sin(phase_t * 5.0)) * 0.25)
			var wait := HUMAN_SERVE_WAIT if serve_tap else (0.6 if warm_on else SERVE_WAIT)
			if phase_t > wait:
				_serve()
		Phase.PLAY:
			if not auto_human:
				_update_cue()
			var h := dt / SUB
			for _i in SUB:
				_ball_step(h)
				if phase != Phase.PLAY:
					break
			if phase == Phase.PLAY and phase_t > RALLY_MAX:
				stalls += 1
				_point(last_team if last_team >= 0 else 0, "stall")
		Phase.POINT:
			_ball_free(dt)
			if warm_on:
				if phase_t > WARM_PAUSE:
					if warm_left <= 0 or warm_t > WARM_MAX:
						end_warmup()
					else:
						start_point()
			elif phase_t > POINT_PAUSE:
				if point_team < 0:
					start_point()
				elif int(points[point_team]) >= points_needed():
					_game(point_team)
				else:
					start_point()
		Phase.GAME:
			_ball_free(dt)
			if phase_t > GAME_PAUSE:
				if int(games[0]) >= GAMES_TO_WIN or int(games[1]) >= GAMES_TO_WIN:
					phase = Phase.OVER
					phase_t = 0.0
					events.append(["match", {"winner": 0 if int(games[0]) > int(games[1]) else 1}])
				else:
					points = [0, 0]
					start_point()
		Phase.OVER:
			_ball_free(dt)
	_players_step(dt)


func over() -> bool:
	return phase == Phase.OVER


## The team that has won the match (0 your pair, 1 the rivals), -1 while it is still open. True from
## the point that decides it, not GAME_PAUSE later when `over` turns: the result is settled there
## (build 20 plan T2, Astra hunt A02: a ✕ in the 2.2 s + END_HOLD after the deciding point threw a
## won match away as "abandoned", no pay, the chapter open).
func decided() -> int:
	if warm_on:
		return -1
	for team in 2:
		if int(games[team]) >= GAMES_TO_WIN:
			return team
	if phase == Phase.POINT and point_team >= 0 and int(points[point_team]) >= points_needed() \
			and int(games[point_team]) + 1 >= GAMES_TO_WIN:
		return point_team
	return -1


## The games as they stand once the deciding point's game is counted ([us, them]).
func final_games() -> Array:
	var g := [int(games[0]), int(games[1])]
	var w := decided()
	if w >= 0 and int(g[w]) < GAMES_TO_WIN:
		g[w] = int(g[w]) + 1
	return g


# --- the ball and the rules -------------------------------------------------------------------

func _ball_free(dt: float) -> void:
	if held:
		return
	var h := dt / SUB
	for _i in SUB:
		ball.step(h)


func _ball_step(h: float) -> void:
	var ev := ball.step(h)
	match ev:
		"cross":
			if side_of(ball.p.x) != last_team:
				crossed = true
		"net":
			events.append(["net", {"p": ball.p}])
		"floor":
			var s := side_of(ball.p.x)
			events.append(["bounce", {"p": ball.p}])
			if s == last_team:
				if not crossed:
					_point(1 - last_team, "net" if absf(ball.p.x - NET_X) < 1.5 else "short")
				else:
					_point(last_team, "back")
			else:
				bounces += 1
				if bounces >= 2:
					_point(last_team, "winner")
		"glass", "mesh":
			var s := side_of(ball.p.x)
			events.append([ev, {"p": ball.p, "legal": bounces >= 1}])
			if s != last_team and crossed and bounces == 0:
				_point(s, "long" if ball.p.x < 0.5 or ball.p.x > LEN - 0.5 else "wide")
			elif s != last_team and bounces >= 1:
				stats["glass"] = int(stats["glass"]) + 1
				off_glass = off_glass or ev == "glass"
		"out":
			var s := side_of(ball.p.x)
			if s != last_team and bounces >= 1:
				_point(last_team, "over")
			else:
				_point(1 - last_team, "out")


func _point(team: int, why: String) -> void:
	if phase != Phase.PLAY:
		return
	live = false
	if not warm_on:
		points[team] = int(points[team]) + 1
		if team == 0:
			stats["points"] = int(stats["points"]) + 1
	point_team = team
	reason = why
	phase = Phase.POINT
	phase_t = 0.0
	stats["rallies"] = int(stats["rallies"]) + 1
	stats["longest"] = maxi(int(stats["longest"]), rally_hits)
	events.append(["point", {"team": team, "why": why, "hits": rally_hits, "shot": last_shot}])


## Something stopped the ball that is no player and no wall (a boar took it, padel_px/guest.gd): the point is
## played again, nobody scores, the same server serves.
func let() -> void:
	if phase != Phase.PLAY:
		return
	live = false
	point_team = -1
	reason = "let"
	phase = Phase.POINT
	phase_t = 0.0
	events.append(["let", {}])


func _game(team: int) -> void:
	games[team] = int(games[team]) + 1
	phase = Phase.GAME
	phase_t = 0.0
	events.append(["game", {"team": team, "games": games.duplicate()}])


func _serve() -> void:
	var s := players[server]
	var dir := 1.0 if s.team == 0 else -1.0
	var from := Vector3(s.pos.x + dir * 0.4, s.pos.y, 0.95)
	var tx := NET_X + dir * rng.randf_range(3.6, 6.2)
	var ty := clampf(WID - s.pos.y + rng.randf_range(-1.0, 1.0), 1.2, WID - 1.2)
	var t := 1.05
	if warm_on:
		# A friendly feed: slow, deep, into your lane.
		tx = NET_X + dir * rng.randf_range(5.0, 6.0)
		ty = clampf(players[0].pos.y + rng.randf_range(-0.6, 0.6), 1.2, WID - 1.2)
		t = 1.35
	held = false
	live = true
	phase = Phase.PLAY
	phase_t = 0.0
	serve_ball = true
	_launch(s, from, Vector2(tx, ty), t, Shot.SERVE, 1.0)


## Sets the ball flying from `from` to land on `to` after `t` s (lengthened until it clears the net).
func _launch(pl: Player, from: Vector3, to: Vector2, t: float, shot: int, q: float) -> void:
	ball.p = from
	ball.v = solve(from, to, t)
	ball.e = float(BOUNCE[shot])
	last_team = pl.team
	crossed = false
	bounces = 0
	petarda = bool(_hit_extra.get("petarda", false))
	off_glass = false
	last_shot = shot
	last_q = q
	rally_hits += 1
	pl.hit_at = time
	pl.hit_q = q
	pl.cool = SWING_COOL
	stats["hits"] = int(stats["hits"]) + 1
	if pl.team == 0:
		stats["pair_hits"] = int(stats["pair_hits"]) + 1
	if pl.human:
		stats["your_hits"] = int(stats["your_hits"]) + 1
		if warm_on and shot != Shot.SERVE:
			# The ball is played out; the match starts after the point once none are left.
			warm_left = maxi(warm_left - 1, 0)
	if shot == Shot.SMASH:
		stats["smashes"] = int(stats["smashes"]) + 1
	if q >= 0.9 and shot != Shot.SERVE:
		stats["perfect"] = int(stats["perfect"]) + 1
	cue_at = -1.0
	var ev := {"who": pl.idx, "team": pl.team, "shot": shot, "q": q, "p": from, "clean": false, "err": 0.0}
	ev.merge(_hit_extra, true)
	_hit_extra = {}
	events.append(["hit", ev])
	_plan(1 - pl.team)
	_home(pl.team, shot, q, to.y)


## The launch velocity from `from` to land on `to` after `t` s, `t` stretched until the ball clears
## the net's tape by 0.15 m.
static func solve(from: Vector3, to: Vector2, t: float) -> Vector3:
	var v := Vector3.ZERO
	for _i in 14:
		v = Vector3((to.x - from.x) / t, (to.y - from.y) / t, (0.5 * G * t * t - from.z) / t)
		if absf(v.x) < 0.01:
			return v
		var tc := (NET_X - from.x) / v.x
		if tc <= 0.0 or tc >= t:
			return v
		var zc := from.z + v.z * tc - 0.5 * G * tc * tc
		if zc > NET_H + 0.15:
			return v
		t += 0.08
	return v


## Hits the ball for `pl` with `shot` (the shot's target, flight time and scatter) at quality `q`.
func _hit(pl: Player, shot: int, q: float) -> void:
	var dir := 1.0 if pl.team == 0 else -1.0
	var from := ball.p
	_human_hitter = pl.human and not auto_human
	if shot == Shot.DRIVE and absf(from.x - NET_X) < 3.2 and bounces == 0:
		shot = Shot.VOLLEY
	if shot == Shot.SMASH:
		pl.jump_v = 3.2
	var to := Vector2.ZERO
	var t := 0.8
	match shot:
		Shot.LOB:
			to = Vector2(NET_X + dir * rng.randf_range(7.4, 9.0), _open_y(pl.team, 0.5))
			t = rng.randf_range(1.6, 1.9)
		Shot.SMASH:
			to = Vector2(NET_X + dir * rng.randf_range(3.0, 5.5), _open_y(pl.team, 1.0))
			t = maxf(Vector2(from.x, from.y).distance_to(to) / (13.0 + 9.0 * q), 0.28)
		Shot.BANDEJA:
			# The padel overhead that keeps the net: deep and sliced, not a winner.
			to = Vector2(NET_X + dir * rng.randf_range(6.8, 8.6), _open_y(pl.team, 0.7))
			t = Vector2(from.x, from.y).distance_to(to) / (13.0 + 2.0 * q)
		Shot.VOLLEY:
			to = Vector2(NET_X + dir * rng.randf_range(3.5, 7.2), _open_y(pl.team, 1.0))
			t = Vector2(from.x, from.y).distance_to(to) / (14.0 + 3.0 * q)
		_:
			var deep := 0
			for o in players:
				if o.team != pl.team and absf(o.pos.x - NET_X) > 6.0:
					deep += 1
			var drop: float = float(taste.get("drop", 0.0)) if pl.team == 1 else 0.0
			if deep == 2 and q > 0.45 and (absf(from.x - NET_X) < 4.5 or (drop > 0.0 and rng.randf() < drop)):
				# A drop shot: the pair is on the back glass, the ball dies short of the net.
				to = Vector2(NET_X + dir * rng.randf_range(1.8, 3.4), _open_y(pl.team, 1.0))
				t = Vector2(from.x, from.y).distance_to(to) / (7.5 + 2.0 * q)
			else:
				to = Vector2(NET_X + dir * rng.randf_range(5.2, 8.2), _open_y(pl.team, 1.0))
				t = Vector2(from.x, from.y).distance_to(to) / (12.5 + 4.0 * q)
	if q >= 0.9:
		t *= 0.9
	if pl.human and not auto_human:
		to = _aim(pl, shot, to, q)
	if pl.team == 1:
		t /= float(taste.get("pace", 1.0))
	t /= _use_power(pl, shot, q)
	var err: float = (1.0 - q) * float(SCATTER[shot])
	to += Vector2(rng.randfn(0.0, err), rng.randfn(0.0, err * 0.8))
	to.y = clampf(to.y, -1.5, WID + 1.5)
	serve_ball = false
	_launch(pl, from, to, maxf(t, 0.25), shot, q)


## The bar and the PETARDA at one return (padel_power.gd, as in the 3D match): what it adds to the ball's
## pace. The hit's event says what happened: `petarda` (this one), `block` or `beaten` (your answer to
## theirs), `glass` (clean off the back glass).
func _use_power(pl: Player, shot: int, q: float) -> float:
	if not power_on or warm_on:
		return 1.0
	var mine := pl.human and not auto_human
	var answers := petarda
	var clean := bool(_hit_extra.get("clean", false))
	var ready := Power.ready(float(bars[pl.team])) and shot in HOT_SHOTS
	var hot := ready and (armed if mine else (pl.team == 1 or auto_human) and q > 0.7 and rng.randf() < 0.6)
	var pace := 1.0
	if mine:
		if answers:
			_hit_extra["block" if clean else "beaten"] = true
		if off_glass and clean:
			_hit_extra["glass"] = true
			pace = Power.GLASS_PACE
		if not hot and _hit_extra.has("err"):
			# The bar's sums count the timing from 0 at the ring to `clean` at its edge.
			var gain := Power.fill(0.0, absf(float(_hit_extra["err"])) / CLEAN_S * 2.0 * Power.SWEET, 2.0 * Power.SWEET, off_glass, answers)
			bars[0] = minf(1.0, float(bars[0]) + gain * HOT_GAIN)
	elif (pl.team == 1 or auto_human) and not hot:
		bars[pl.team] = minf(1.0, float(bars[pl.team]) + Power.GAIN_COMPUTER * HOT_GAIN)
	if hot:
		bars[pl.team] = 0.0
		stats["petardas"] = int(stats["petardas"]) + (1 if pl.team == 0 else 0)
		armed = false if mine else armed
		_hit_extra["petarda"] = true
		pace = Power.PACE
	return pace


## Where you send it (critique 3.2): timing leans the ball, the stick places it. No stick: a tap on
## the ring (CZYSTO) keeps the open spot, an early one pulls it cross-court, a late one down the line
## (1.3 m from the side fence: the poor tap that leans goes into it). The stick at contact: up or down
## picks the corner (1 m from the fence), towards the net deep, away from it a drop (from q 0.8).
func _aim(pl: Player, shot: int, to: Vector2, q: float) -> Vector2:
	var near := pl.pos.y < WID * 0.5
	var dir := 1.0 if pl.team == 0 else -1.0
	if stick.length() > 0.35:
		var out := to
		if absf(stick.y) > 0.35:
			out.y = WID - 1.0 if stick.y > 0.0 else 1.0
			_hit_extra["aimed"] = 1
		if shot != Shot.LOB and absf(stick.x) > 0.5:
			if stick.x * dir > 0.0:
				out.x = NET_X + dir * 8.4
				_hit_extra["aimed"] = 1
			elif q >= 0.8:
				out.x = NET_X + dir * 2.6
				_hit_extra["aimed"] = 1
		return out
	if is_nan(_aim_err) or absf(_aim_err) <= CLEAN_S:
		return to
	var lean := clampf(-(_aim_err - signf(_aim_err) * CLEAN_S) / 0.10, -1.0, 1.0)
	var line_y := 1.3 if near else WID - 1.3
	var cross_y := WID - 1.3 if near else 1.3
	to.y = lerpf(to.y, line_y if lean > 0.0 else cross_y, absf(lean) * 0.85)
	return to


## The y on the far side most away from the two rivals (`spread` 0..1: how hard it tries).
func _open_y(team: int, spread: float) -> float:
	if _human_hitter:
		spread = minf(spread, HUMAN_SPREAD)
	var best := WID * 0.5
	var best_d := -1.0
	for k in 7:
		var y := 1.4 + (WID - 2.8) * k / 6.0
		var d := INF
		for pl in players:
			if pl.team != team:
				# The friend covers 1.4x his lane, so the rivals' shots find yours.
				d = minf(d, absf(pl.pos.y - y) / (1.4 if pl.idx == 1 else 1.0))
		d += rng.randf() * (1.0 - spread) * 4.0
		if d > best_d:
			best_d = d
			best = y
	return best


## Where `team` goes after hitting `shot` at quality `q`: a pair moves as one, up to the net after
## an attacking ball (a deep lob, a volley, an overhead, a good drive from near the net), back by
## the glass after a defensive one; each in their lane, shifted towards where the ball went.
func _home(team: int, shot: int, q := 0.7, to_y := WID * 0.5) -> void:
	var dir := 1.0 if team == 0 else -1.0
	var hitter_x := 0.0
	for pl in players:
		if pl.team == team and pl.hit_at == time:
			hitter_x = absf(pl.pos.x - NET_X)
	var up: bool = (team == 1 and bool(taste.get("net", false)) and shot != Shot.SERVE) or shot in [Shot.VOLLEY, Shot.SMASH, Shot.BANDEJA] or (shot == Shot.LOB and q > 0.55) \
			or (shot == Shot.DRIVE and q > 0.7 and hitter_x < 6.5)
	var line := NET_LINE if up else BACK_LINE
	var shift := (to_y - WID * 0.5) * 0.3
	for pl in players:
		if pl.team != team:
			continue
		pl.target = Vector2(NET_X - dir * line, (2.6 if pl.idx % 2 == 0 else 7.4) + shift)
		pl.planned = false
		pl.react = 0.0


## Reads the ball for `team`: simulates its flight ahead and picks, for the player who can get there
## first, the spot to take it (a comfortable height after the bounce, a volley near the net, or a
## smash); the other covers. The AI's dice: a misjudged ball is chased but not hit.
func _plan(team: int) -> void:
	if warm_on and team == 1:
		# The warm-up: the rivals watch your shot land, the next feed comes.
		for pl in players:
			if pl.team == 1:
				pl.planned = false
		return
	var b := ball.copy()
	var bn := 0
	var cr := false
	var cands: Array = []
	var t := 0.0
	var h := 1.0 / 60.0
	var team_side := false
	var walled := false
	while t < 3.4:
		var ev := b.step(h)
		t += h
		if ev == "out":
			break
		if ev == "cross":
			cr = true
		if ev == "floor" and side_of(b.p.x) == team:
			bn += 1
			if bn >= 2:
				break
		if ev in ["glass", "mesh"] and side_of(b.p.x) == team and bn == 0 and cr:
			break
		if ev in ["glass", "mesh"] and side_of(b.p.x) == team:
			walled = true
		if side_of(b.p.x) != team:
			if team_side:
				break
			continue
		team_side = true
		var z := b.p.z
		var ok := false
		var smash := false
		if bn == 1 and z > 0.25 and z < REACH_H:
			ok = true
		elif bn == 0 and not serve_ball:
			if z > 1.9 and z < JUMP_H - 0.1:
				ok = true
				smash = true
			elif z > 0.3 and z < REACH_H and absf(b.p.x - NET_X) < 4.5:
				ok = true
		if ok:
			cands.append([time + t, b.p, smash, absf(z - SWEET_Z), walled])
	var mates: Array[Player] = []
	for pl in players:
		if pl.team == team:
			mates.append(pl)
	var best_pl: Player = null
	var best_c: Array = []
	var best_score := INF
	var raw := [INF, INF]
	for pl in mates:
		# Each player's own ball: the earliest comfortable moment they reach with time to spare
		# (the read, the first step and settling count), else the one with the most time to spare.
		var react := REACT * (1.4 - pl.skill) + 0.14
		var pick: Array = []
		var pick_slack := -INF
		var spare: Array = []
		for c: Array in cands:
			var p: Vector3 = c[1]
			var run := maxf(Vector2(p.x, p.y).distance_to(pl.pos) - REACH * 0.45, 0.0)
			var sl := float(c[0]) - time - react - run / pl.speed
			if sl > 0.12 and spare.is_empty():
				spare = c
			if sl > pick_slack:
				pick_slack = sl
				pick = c
		var c2: Array = spare if not spare.is_empty() else pick
		if c2.is_empty() or pick_slack < -0.05:
			continue
		var p2: Vector3 = c2[1]
		var score := float(c2[0]) - time + float(c2[3]) * 0.6 + (0.0 if not spare.is_empty() else 0.6)
		if pl.team == 0:
			raw[0 if pl.human else 1] = score
		if pl.human and p2.y < WID * 0.5:
			score -= 0.5
		if not pl.human and pl.team == 0 and p2.y < WID * 0.5:
			score += 0.5
		if score < best_score:
			best_score = score
			best_pl = pl
			best_c = c2
	if best_pl == null and not cands.is_empty():
		# Nobody gets there in time: the nearest chases the last chance.
		var last: Array = cands[-1]
		var lp: Vector3 = last[1]
		var nd := INF
		for pl in mates:
			var d := pl.pos.distance_to(Vector2(lp.x, lp.y))
			if d < nd:
				nd = d
				best_pl = pl
				best_c = last
	for pl in mates:
		pl.planned = false
	if best_pl == null:
		return
	var bp: Vector3 = best_c[1]
	var dir := 1.0 if team == 0 else -1.0
	if best_pl.human and float(raw[1]) < float(raw[0]) and not auto_human:
		# The friend was nearer, and leaves it to you.
		events.append(["yours", {}])
	best_pl.planned = true
	best_pl.plan_p = bp
	best_pl.plan_t = float(best_c[0])
	best_pl.target = Vector2(bp.x - dir * 0.35, bp.y + (0.3 if bp.y < WID * 0.5 else -0.3))
	# How hard this ball is: the shot's pressure, its pace, how little time is left to get there,
	# a ball off the glass a little harder. A misread one is either chased and missed, or reached
	# with a poor contact.
	# The time to spare: the best over every reachable moment (they can wait for a better ball).
	var slack := -1.0
	for c: Array in cands:
		var cp: Vector3 = c[1]
		slack = maxf(slack, float(c[0]) - time - Vector2(cp.x, cp.y).distance_to(best_pl.pos) / best_pl.speed)
	var pace := ball.v.length()
	var diff := float(PRESSURE[last_shot]) * last_q + QDIFF * maxf(last_q - 0.45, 0.0) + clampf((pace - 13.0) / 28.0, 0.0, 0.3) \
			+ clampf(0.3 - slack, 0.0, 0.5) * 0.7 + (0.05 if bool(best_c[4]) else 0.0)
	if petarda:
		diff += HOT_PRESSURE
	if team == 1:
		diff *= float(taste.get("err", 1.0))
	var floor_p := 0.4 if team == 0 else (HOT_OK_MIN if petarda else 1.0 - (1.0 - OK_MIN) * float(taste.get("err", 1.0)))
	var ok_p := clampf(1.0 - diff * (1.7 - best_pl.skill), floor_p, 0.985)
	var read := (best_pl.human and not auto_human) or rng.randf() < ok_p
	best_pl.will_reach = true
	best_pl.botch = false
	best_pl.react = REACT * (1.4 - best_pl.skill)
	best_pl.last_d = 99.0
	if not read:
		if rng.randf() < 0.5:
			best_pl.will_reach = false
			best_pl.target += Vector2(rng.randf_range(-1.0, 1.0), rng.randf_range(-1.6, 1.6))
		else:
			best_pl.botch = true
	# The partner covers: the same line as the one taking it (a pair moves together), the other lane.
	var line_x := clampf(absf(best_pl.target.x - NET_X), NET_LINE, BACK_LINE)
	if last_shot == Shot.LOB:
		# A lobbed pair keeps one back: the partner covers deep rather than at the tape.
		line_x = maxf(line_x, (NET_LINE + BACK_LINE) * 0.5)
	for pl in mates:
		if pl != best_pl:
			pl.target = Vector2(NET_X - dir * line_x, 7.4 if bp.y < WID * 0.5 else 2.6)
			pl.react = REACT


# --- the players ------------------------------------------------------------------------------

func _players_step(dt: float) -> void:
	for pl in players:
		pl.cool = maxf(pl.cool - dt, 0.0)
		if pl.jump_v != 0.0 or pl.jump > 0.0:
			pl.jump_v -= G * 1.4 * dt
			pl.jump = maxf(pl.jump + pl.jump_v * dt, 0.0)
			if pl.jump <= 0.0:
				pl.jump_v = 0.0
		var want := Vector2.ZERO
		# B20-36 (F 2026-12-10, "it feels automatic"): while the left thumb holds the stick, it runs you
		# (and still aims the shot at contact, `_aim`); let go and the auto-run takes you to the ball.
		if pl.human and not auto_human and steering():
			want = stick.limit_length(1.0) * pl.speed * 0.9
		elif pl.react > 0.0:
			pl.react -= dt
		else:
			var to := pl.target - pl.pos
			var sp := pl.speed * (0.9 if pl.human else 1.0)
			if phase != Phase.PLAY:
				sp *= 0.6
			if to.length() > 0.08:
				want = to.normalized() * minf(sp, to.length() * 6.0)
		pl.vel = pl.vel.lerp(want, minf(dt * 12.0, 1.0))
		pl.pos += pl.vel * dt
		var lo := 0.3 if pl.team == 0 else NET_X + 0.35
		var hi := NET_X - 0.35 if pl.team == 0 else LEN - 0.3
		pl.pos = Vector2(clampf(pl.pos.x, lo, hi), clampf(pl.pos.y, 0.3, WID - 0.3))
		pl.run += pl.vel.length() * dt
		if pl.swing >= 0.0:
			pl.swing += dt
			if pl.commit_at >= 0.0:
				# A booked swing: the racket winds up, then the hit lands on the best contact.
				var smash_ok := pl.swing_shot == Shot.DRIVE
				if time >= pl.commit_at - 0.001:
					if can_hit(pl, smash_ok) or _near_hit(pl, smash_ok):
						_human_hit(pl)
					elif time > pl.commit_at + 0.12:
						pl.swing = -1.0
						pl.commit_at = -1.0
						pl.cool = SWING_COOL
						events.append(["whiff", {"who": pl.idx}])
			elif can_hit(pl, pl.swing_shot == Shot.DRIVE):
				_human_hit(pl)
			elif pl.swing > SWING_S:
				pl.swing = -1.0
				pl.cool = SWING_COOL
				events.append(["whiff", {"who": pl.idx}])
		elif phase == Phase.PLAY and (not pl.human or auto_human):
			_ai_tick(pl)


## The stick runs your player now (held past a small dead zone); otherwise the auto-run does.
func steering() -> bool:
	return stick.length() > STICK_DEAD


## True when `pl` can hit the ball now: it is live, on their side, theirs to play (bounced at most
## once, the serve only after its bounce), in reach; `smash` allows a jumping contact.
func can_hit(pl: Player, smash := true) -> bool:
	if phase != Phase.PLAY or not live or last_team == pl.team or pl.cool > 0.0:
		return false
	if side_of(ball.p.x) != pl.team or bounces > 1 or (serve_ball and bounces == 0):
		return false
	var z := ball.p.z
	if z < 0.12 or z > (JUMP_H if smash else REACH_H):
		return false
	return Vector2(ball.p.x, ball.p.y).distance_to(pl.pos) < _reach(pl)


## The racket's reach: a player at a run stretches for it (the lunge), one standing still doesn't.
func _reach(pl: Player) -> float:
	return REACH + LUNGE * clampf(pl.vel.length() / maxf(pl.speed, 0.1), 0.0, 1.0)


## The contact's quality: the ball near the middle of the reach at the sweet height is 1.
func quality(pl: Player) -> float:
	return _q_at(Vector2(ball.p.x, ball.p.y).distance_to(pl.pos) / _reach(pl), ball.p.z)


static func _q_at(d: float, z: float) -> float:
	var hz := absf(z - SWEET_Z) / 1.4
	if z > REACH_H:
		hz = 0.15
	return clampf(1.0 - 0.55 * d - 0.6 * hz, 0.0, 1.0)


## A booked contact the legs did not quite make: the ball is within a hand's width more than the reach.
func _near_hit(pl: Player, smash: bool) -> bool:
	if phase != Phase.PLAY or not live or last_team == pl.team or side_of(ball.p.x) != pl.team:
		return false
	if bounces > 1 or (serve_ball and bounces == 0) or ball.p.z < 0.12 or ball.p.z > (JUMP_H if smash else REACH_H):
		return false
	return Vector2(ball.p.x, ball.p.y).distance_to(pl.pos) < _reach(pl) * 1.25


## The tap's grade by its error (s, + early, - late): CZYSTO 1.0, DOBRZE 0.8, 0.6, then 0.4.
static func grade(err: float) -> float:
	var e := absf(err)
	if e <= CLEAN_S:
		return 1.0
	if e <= GOOD_S:
		return 0.8
	if e <= OK_S:
		return 0.6
	return 0.4


func _human_hit(pl: Player) -> void:
	var shot := pl.swing_shot
	if shot == Shot.DRIVE and ball.p.z > 1.85 and bounces == 0:
		shot = Shot.SMASH
	var q := minf(quality(pl), RIM_Q)
	if pl.commit_at >= 0.0:
		# The booked swing: the tap's grade, a little less when the legs were late.
		var pq := clampf(quality(pl) / 0.85, 0.0, 1.0)
		q = grade(pl.commit_err) * (0.8 + 0.2 * pq)
		var clean := absf(pl.commit_err) <= CLEAN_S
		_hit_extra = {"err": pl.commit_err, "clean": clean}
		_aim_err = pl.commit_err
		if clean:
			stats["clean"] = int(stats["clean"]) + 1
	pl.swing = -1.0
	pl.commit_at = -1.0
	_hit(pl, shot, q)
	_aim_err = NAN


# --- the cue: where your best contact is -------------------------------------------------------

## Where `pl` will be in `tau` s: the auto-run walks to the plan's target (after the read).
func _pos_at(pl: Player, tau: float) -> Vector2:
	var go := tau - maxf(pl.react, 0.0)
	if go <= 0.0:
		return pl.pos
	var to := pl.target - pl.pos
	var sp := pl.speed * (0.9 if pl.human else 1.0)
	return pl.pos + to.normalized() * minf(to.length(), sp * go)


## The best contact the ball's flight offers `pl`: {t (sim time), p, q, smash}, or {} when it never
## comes into reach in SCAN_S s. A copy of the ball is flown ahead at 60 Hz; the contact is the
## moment of best quality (nearest the middle of the reach, at the sweet height).
func _scan_contact(pl: Player, smash_ok := true) -> Dictionary:
	if phase != Phase.PLAY or not live or last_team == pl.team or last_team < 0:
		return {}
	var b := ball.copy()
	var bn := bounces
	var t := 0.0
	var h := 1.0 / 60.0
	var best := {}
	var best_q := 0.0
	var reach := REACH + LUNGE * 0.5
	while t < SCAN_S:
		var ev := b.step(h)
		t += h
		if ev == "net" or ev == "out":
			break
		var s := side_of(b.p.x)
		if ev == "floor":
			if s != pl.team:
				break
			bn += 1
			if bn >= 2:
				break
		if (ev == "glass" or ev == "mesh") and s == pl.team and bn == 0:
			break
		if s != pl.team or bn > 1 or (serve_ball and bn == 0):
			continue
		var z := b.p.z
		if z < 0.12 or z > (JUMP_H if smash_ok else REACH_H):
			continue
		var d := Vector2(b.p.x, b.p.y).distance_to(_pos_at(pl, t)) / reach
		if d > 1.0:
			continue
		var q := _q_at(d, z)
		if q > best_q + 0.0005:
			best_q = q
			best = {"t": time + t, "p": b.p, "q": q, "smash": z > 1.85 and bn == 0}
	return best


## Keeps `cue_at` (your best contact, absolute sim time) up to date while a ball is coming. Once the
## peak is behind us the last value stays (a late tap is judged against it) until the next hit.
func _update_cue() -> void:
	var me := players[0]
	if phase != Phase.PLAY or not live or last_team == 0 or last_team < 0:
		cue_at = -1.0
		return
	if me.swing >= 0.0:
		return
	var c := _scan_contact(me)
	if c.is_empty():
		if cue_at >= 0.0 and time - cue_at > 0.35:
			cue_at = -1.0
		return
	if float(c["t"]) - time > 0.03 or cue_at < 0.0:
		cue_at = float(c["t"])
		cue_p = c["p"]


## Seconds until the ring closes (the ideal tap), or INF with no cue.
func cue_left() -> float:
	return INF if cue_at < 0.0 else cue_at - LEAD - time


## The AI (rivals, partner, the human on autopilot): hits a planned ball when it is at a good height
## or about to get away, with a shot by the situation.
func _ai_tick(pl: Player) -> void:
	if not pl.planned or not pl.will_reach or not can_hit(pl):
		return
	var z := ball.p.z
	var good := z > 0.45 and z < 1.75
	var smash := z > 1.95 and bounces == 0
	var d := Vector2(ball.p.x, ball.p.y).distance_to(pl.pos)
	var leaving := d > REACH * 0.7 and d > pl.last_d
	pl.last_d = d
	var going := (bounces == 1 and ball.v.z < 0.0 and z < 0.55) or time > pl.plan_t + 0.05 or leaving
	if not (good or smash or going):
		return
	var shot := _choose(pl, smash)
	var q := clampf(pl.skill * rng.randf_range(0.85, 1.25) - (0.15 if going else 0.0), 0.0, 1.0)
	if pl.botch:
		pl.botch = false
		_error(pl)
		return
	_hit(pl, shot, q)
	if pl.human:
		pl.swing = -1.0


## The AI's shot, padel's way: a high ball at the net is a smash for a winner or a bandeja to keep
## the net; from the back, a pair at the net gets a lob over them, a defensive ball off the glass
## is lobbed to win the net back; a pair at the back gets a drive or, near the net, a volley.
func _choose(pl: Player, smash: bool) -> int:
	var at_net := 0
	for o in players:
		if o.team != pl.team and absf(o.pos.x - NET_X) < 4.5:
			at_net += 1
	var my_d := absf(pl.pos.x - NET_X)
	var like := taste if pl.team == 1 else {}
	if smash:
		# Close to the net and a good player: go for it; deeper, the bandeja keeps the net.
		var go := 0.35 + pl.skill * 0.5 - maxf(my_d - 3.0, 0.0) * 0.12
		return Shot.SMASH if rng.randf() < go * float(like.get("smash", 1.0)) else Shot.BANDEJA
	if my_d < 4.0:
		return Shot.LOB if (at_net == 0 and rng.randf() < 0.08) else Shot.DRIVE
	var lob_p := 0.12
	if at_net == 2:
		lob_p = 0.5
	elif at_net == 1:
		lob_p = 0.28
	if my_d > 6.5 and bounces == 1 and ball.p.z < 0.9:
		lob_p += 0.15
	return Shot.LOB if rng.randf() < lob_p * float(like.get("lob", 1.0)) else Shot.DRIVE


## A misread ball, reached: a poor contact that loses the point, padel's usual ways: into the net,
## long into the far glass, or wide into the side fence.
func _error(pl: Player) -> void:
	var dir := 1.0 if pl.team == 0 else -1.0
	var from := ball.p
	var roll := rng.randf()
	if roll < 0.45:
		# Into the net: flat, low, short of the tape.
		ball.p = from
		ball.v = Vector3(dir * rng.randf_range(9.0, 13.0), rng.randf_range(-1.5, 1.5), rng.randf_range(-0.5, 1.0))
		ball.e = BOUNCE[Shot.DRIVE]
		last_team = pl.team
		crossed = false
		bounces = 0
		petarda = false
		off_glass = false
		last_shot = Shot.DRIVE
		last_q = 0.0
		rally_hits += 1
		pl.hit_at = time
		pl.hit_q = 0.0
		pl.cool = SWING_COOL
		stats["hits"] = int(stats["hits"]) + 1
		events.append(["hit", {"who": pl.idx, "team": pl.team, "shot": Shot.DRIVE, "q": 0.0, "p": from}])
		_home(pl.team, Shot.DRIVE, 0.0)
		for o in players:
			if o.team != pl.team:
				o.planned = false
		return
	var to := Vector2(NET_X + dir * rng.randf_range(10.6, 12.0), rng.randf_range(1.0, WID - 1.0))
	if roll > 0.75:
		to = Vector2(NET_X + dir * rng.randf_range(4.0, 8.0), -1.2 if rng.randf() < 0.5 else WID + 1.2)
	_launch(pl, from, to, rng.randf_range(0.7, 0.95), Shot.DRIVE, 0.0)
