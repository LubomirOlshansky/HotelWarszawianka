extends RefCounted
## The picture at a stop of the wedding quest (wedding.gd; docs/design/wedding-quest.md "The photo: one tap") as
## rules and as a scene, no node: which second of the couple's round is which verdict, and who stands, walks and
## kisses where, as an entry for scene_cast.gd. What everybody does in the round is data/wedding.json's `play`, a
## list of keys [second, right, towards the camera, turn, pose, up, lean] from the couple's place.
##
## A round is ROUND s: they get ready, the guests shout "Gorzko!" (CALL), the moment comes (MOMENT), and then
## something goes wrong (MISHAP). The clips: `loop` they wait for the car, `act` they come from it, `after` the
## round, `leave` the way back.

const Cast := preload("res://scripts/scene_cast.gd")

## What a picture is, worst first: the best one goes in the album.
enum Verdict { OUTTAKE, ALBUM, FRAME }
const NAMES := ["outtake", "album", "frame"]

const ROUND := Cast.AFTER_LOOP
const CALL := 1.6
const MOMENT := Vector2(2.2, 3.9)
const MISHAP := Vector2(4.2, 5.6)
## The walk from the car: m/s, and its seconds at least and at most.
const WALK := 4.0
const WALK_T := Vector2(1.0, 4.0)
## A stop's step (`feet`, m) is under everybody this near the couple's place (m).
const STEP_R := 5.5


## What a picture taken at second `t` of the scene's round is.
static func verdict(t: float) -> Verdict:
	var u := fposmod(t, ROUND)
	if u >= MOMENT.x and u < MOMENT.y:
		return Verdict.FRAME
	return Verdict.OUTTAKE if u >= MISHAP.x and u < MISHAP.y else Verdict.ALBUM


## "Gorzko!" is in the air: from the shout to the end of the moment.
static func calling(t: float) -> bool:
	var u := fposmod(t, ROUND)
	return u >= CALL and u < MOMENT.y


## How long the couple walk from the car, `m` metres away.
static func walk_time(row: Dictionary, m: float) -> float:
	return WALK_T.x if row["waiting"] else clampf(m / WALK, WALK_T.x, WALK_T.y)


## The ground under the figures: the map's, with the stop's step round the couple's place.
static func ground(row: Dictionary, height: Callable) -> Callable:
	var feet := float(row.get("feet", 0.0))
	var at := Vector2(row["couple"][0], row["couple"][1])
	return func(x: float, z: float) -> float:
		return float(height.call(x, z)) + (feet if Vector2(x, z).distance_to(at) < STEP_R else 0.0)


## A photo stop as a scene of scene_cast.gd: `along` is the picture's right, across is towards the camera. `cars`
## (where the player's car and the leader's stand, [Vector2]s on the map, keys "car" and "lead") is empty while the
## player is on the way: then only those who wait at the place are there.
static func scene(row: Dictionary, party: Array, cars: Dictionary, walk: float) -> Dictionary:
	var yaw := deg_to_rad(float(row["look"]))
	var right := Vector2(cos(yaw), -sin(yaw))
	var front := Vector2(sin(yaw), cos(yaw))
	var at := Vector2(row["couple"][0], row["couple"][1])
	var cast: Array = []
	for one: Dictionary in party + row.get("extras", []):
		var m := one.merged(row.get("spots", {}).get(one["who"], {}), true)
		if m["who"] in row.get("away", []):
			continue
		var comes: bool = m["from"] != "place" and not row["waiting"]
		if cars.is_empty() and comes:
			continue
		var home := Vector2(m["at"][0], m["at"][1])
		var door := home
		if m["from"] != "place" and not cars.is_empty():
			var d: Vector2 = cars[m["from"]] - at
			door = Vector2(d.dot(right), d.dot(front))
		cast.append(_member(m, home, door, comes, walk, row.get("play", {}).get(m["who"], [])))
		if m["who"] == "bozenka":
			cast.append(_hat(cast[-1], row.get("play", {}).get("hat", [])))
	return {"id": "wedding_" + str(row["id"]), "at": row["couple"], "along": [right.x, right.y], "radius": 22.0,
			"look": [0, 0, 1], "things": "wedding_photo", "loop": ROUND, "act": walk, "cast": cast}


static func _member(m: Dictionary, home: Vector2, door: Vector2, comes: bool, walk: float, play: Array) -> Dictionary:
	var turn: float = m["turn"]
	var out := {"id": m["who"], "fall": true, "escape": [[home.x - 2.5, home.y - 2.0], [home.x + 2.5, home.y - 2.0]]}
	for key: String in ["thing", "paint", "trousers", "size"]:
		if m.has(key):
			out[key] = m[key]
	if m.get("hidden", false):
		# A veil, a pigeon, a skater: only in their second of the round.
		out["loop"] = [[0.0, home.x, home.y, turn, "gone"]]
		out["escape"] = []
	else:
		out["loop"] = [[0.0, home.x, home.y, turn, "stand"]]
	if comes:
		out["act"] = [[0.0, door.x, door.y, facing(home - door), "walk"], [walk - 0.1, home.x, home.y, facing(home - door), "walk"],
				[walk, home.x, home.y, turn, "stand"]]
	else:
		out["act"] = out["loop"]
	if not play.is_empty():
		out["after"] = play
	elif m.get("hidden", false):
		out["after"] = out["loop"]
	else:
		# Whoever has no part of their own cheers at the moment.
		out["after"] = [[0.0, home.x, home.y, turn, "stand"], [CALL, home.x, home.y, turn, "up", 0.0], [CALL + 0.3, home.x, home.y, turn, "up", 0.22],
				[CALL + 0.6, home.x, home.y, turn, "up", 0.0], [MOMENT.y, home.x, home.y, turn, "stand"]]
	if m["from"] != "place":
		out["leave"] = [[0.0, home.x, home.y, facing(door - home), "walk"], [walk, door.x, door.y, facing(door - home), "gone"]]
	else:
		out["leave"] = [[0.0, home.x, home.y, turn, "gone" if m.get("hidden", false) else "up"]]
	return out


## Aunt Bożenka's hat goes where she goes, unless the wind has it (`play`).
static func _hat(aunt: Dictionary, play: Array) -> Dictionary:
	var out := {"id": "hat", "thing": "hat", "held": aunt["id"], "size": aunt.get("size", 1.0)}
	for clip: String in Cast.CLIP_KEYS:
		if aunt.has(clip):
			out[clip] = (aunt[clip] as Array).map(func(k: Array) -> Array: return k.slice(0, 4) + [""] + k.slice(5))
	if not play.is_empty():
		out["after"] = play
	return out


## The turn (degrees) of somebody who walks `way`.
static func facing(way: Vector2) -> float:
	return rad_to_deg(atan2(way.x, way.y))
