## Tick-stamped benchmark hand and shared replay helpers for the standalone padel checks.
extends RefCounted

const Match := preload("res://scripts/padel3d/match_sim.gd")
const TRACES := "res://tools/fixtures/padel3d_traces/"

var policy: String
var seq: int = 0
var released: int = -1
var flight: int = -1
var variation: int = 0
var omit: bool = false
var random := RandomNumberGenerator.new()
var command: Dictionary = {"seq": 0, "shot": &"drive", "aim_x": 0.0, "depth": 0.69}
var inputs: Dictionary = {0: command}


func _init(hand: String, seed_value: int = 1, assist: float = 1.0) -> void:
	policy = hand
	random.seed = seed_value
	command.movement_assist = assist
	command.power = 0.66 if policy == "steady" else 0.62


func next(sim: Match) -> Dictionary:
	if policy == "bots":
		return {}
	var fire: bool = sim.phase == &"ready" and sim.score.server() == 0 and sim.tick % 30 == 0
	if fire:
		command.shot = &"drive"
		command.depth = 0.69
		command.power = 0.66 if policy == "steady" else 0.62
	elif sim.phase == &"rally" and released < sim._last_hit_tick:
		if policy == "steady":
			if sim.receiver == 0:
				var eta: int = sim.contact_eta(0)
				fire = eta > 0 and eta <= 17
		elif sim.side_of(sim.last_player) != sim.side_of(0):
			if flight != sim._last_hit_tick:
				flight = sim._last_hit_tick
				var jitter: int = 13 if policy == "casual" else 5
				variation = random.randi_range(-jitter, jitter)
				omit = policy == "casual" and random.randf() < 0.08
			var eta: int = sim.contact_eta(0)
			if eta > 0 and not omit:
				var high: bool = sim.is_high(0)
				var lead: int = 21 if high else (17 if _bounced_at_contact(sim, eta) else 14)
				fire = eta <= lead + variation
				if fire:
					command.shot = &"drive"
					command.depth = 0.69
					if policy == "casual" and random.randf() < 0.08:
						command.shot = &"lob"
					elif policy == "lobber":
						# The review of 2026-12-22: the same deep lob to the right, again and again.
						command.shot = &"lob"
						command.depth = 1.0
						command.power = 1.0
					elif policy == "aggressive":
						if high:
							command.shot = &"smash"
						elif absf(sim.players[2].position.y) < 4.0 and absf(sim.players[3].position.y) < 4.0:
							command.shot = &"lob"
						elif seq % 2 == 0:
							command.depth = 0.86
		if fire:
			released = sim.tick
	if fire:
		seq += 1
		command.seq = seq
		command.aim_x = sin(seq * 7.3) * 0.8
		command.petarda = sim.power_on
		if policy == "lobber" and sim.phase == &"rally":
			command.aim_x = 1.0
		if policy == "aggressive" and sim.phase == &"rally":
			command.aim_x = signf(sin(seq * 7.3)) * (0.96 if seq % 2 == 0 else 0.27)
	return inputs


func _bounced_at_contact(sim: Match, eta: int) -> bool:
	if sim.bounces > 0:
		return true
	for tick: int in sim._flight.impact_ticks:
		if tick > sim.tick + eta:
			break
		if tick <= sim.tick:
			continue
		for impact: Dictionary in sim._flight.contacts[tick]:
			if impact.type == &"floor" and Vector3(impact.position).z * sim.side_of(0) > 0.0:
				return true
	return false


static func serve_trial(row: Dictionary) -> Dictionary:
	var seed_value: int = hash([int(row.seed), row.power, row.ax, row.depth])
	var sim := Match.new(&"quick", seed_value, int(row.d))
	var command: Dictionary = {0: {"seq": 0, "aim_x": row.ax, "depth": row.depth, "power": row.power}}
	var result: Dictionary = {"struck": {}, "floor": {}, "returned": false, "legal": true,
		"ended": false, "reason": &"Timeout"}
	for frame: int in range(600):
		for event: Dictionary in sim.step(command):
			if event.type == &"hit":
				if result.struck.is_empty() and event.player == 0:
					result.struck = event
				else:
					result.returned = event.player == 2
					result.ended = true
			elif event.type == &"floor" and not result.struck.is_empty() and result.floor.is_empty():
				result.floor = event
			elif event.type == &"fault" or (event.type == &"call" and event.reason == &"let"):
				result.legal = false
				result.reason = event.reason
				result.ended = true
			elif event.type == &"point":
				result.reason = event.reason
				result.ended = true
		if result.ended:
			break
	return result


static func point_hits(event: Dictionary) -> Vector2i:
	return Vector2i(int(event.hits), int(event.team == 0))
