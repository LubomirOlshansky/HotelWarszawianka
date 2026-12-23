extends RefCounted
## A light choreography as data, for the Młotek reel (promo_reel_mlotek.gd, `--reel=mlotek,dance_NAME`):
## game/data/promo/mlotek_NAME.json, so that a new dance is a new list of cues and no new code.
##
## {"length": s, "tram": s, "cues": [CUE, ...]}. A cue:
##   t      when (s)
##   who    a group or a list of them (the rig's `_dance_items`), "all" for every light but the city and the awake window
##   do     "set": go to `to` over `in` s and stay; "hit": jump to `to` within `in` s, hold `hold` s, fade
##          with time constant `out`; "dip": the same envelope, but it takes the share `to` of the light away
##   pick   which of them: floor, x, y, u, rand (each [from, to]), windows ([[floor, row], ...])
##   order  {"by": up|down|left|right|out|in|random, "span": s, "from": [x, y], "ease": e}: the cue runs through the
##          chosen lights in that order instead of reaching all of them at once
## x and y are shares of the picture from its left and its top. The levels run on over the loop's seam:
## the first cue starts from where the last one left the light.

const PICKS := ["floor", "x", "y", "u", "rand"]


static func read(dance: String) -> Dictionary:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/promo/mlotek_%s.json" % dance))
	return parsed if parsed is Dictionary else {}


## Every single window the cues name: these get a lamp of their own.
static func windows(dance: Dictionary) -> Dictionary:
	var out := {}
	for cue: Dictionary in dance["cues"]:
		for w: Array in (cue.get("pick", {}) as Dictionary).get("windows", []):
			out[Vector2i(int(w[0]), int(w[1]))] = 0.0
	return out


## Per item its own moves in time order: [time, kind, to, in, hold, out].
static func compile(dance: Dictionary, items: Array[Dictionary]) -> Array[Array]:
	var plan: Array[Array] = []
	for i in items.size():
		plan.append([])
	for cue: Dictionary in dance["cues"]:
		var chosen: Array[int] = []
		for i in items.size():
			if _fits(cue, items[i]):
				chosen.append(i)
		if chosen.is_empty():
			push_warning("dance: no light for %s" % JSON.stringify(cue))
		var wait := _waits(cue.get("order", {}), items, chosen)
		for k in chosen.size():
			plan[chosen[k]].append([float(cue["t"]) + wait[k], String(cue["do"]), float(cue["to"]),
					maxf(float(cue.get("in", 0.04)), 0.001), float(cue.get("hold", 0.0)), maxf(float(cue.get("out", 0.3)), 0.001)])
	for moves: Array in plan:
		moves.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	return plan


static func level(moves: Array, t: float, length: float) -> float:
	var light := 1.0
	for m: Array in moves:
		if m[1] == "set":
			light = m[2]
	for back: float in [length, 0.0]:   # the round before runs into this one
		for m: Array in moves:
			if m[1] == "set":
				light = lerpf(light, m[2], smoothstep(m[0] - back, m[0] - back + m[3], t))
	var top := 0.0
	for m: Array in moves:
		if m[1] == "set":
			continue
		var age := fposmod(t - float(m[0]), length)
		var env: float = float(m[2]) * minf(age / float(m[3]), 1.0) * exp(-maxf(age - float(m[3]) - float(m[4]), 0.0) / float(m[5]))
		if m[1] == "dip":
			light *= 1.0 - clampf(env, 0.0, 1.0)
		else:
			top = maxf(top, env)
	return maxf(light, top)


static func _fits(cue: Dictionary, item: Dictionary) -> bool:
	var who: Variant = cue["who"]
	var groups: Array = who if who is Array else [who]
	if not (groups.has(item["who"]) or groups.has("all") and item["who"] not in ["city", "awake"]):
		return false
	var pick: Dictionary = cue.get("pick", {})
	for key: String in PICKS:
		if pick.has(key) and (float(item.get(key, -1.0)) < float(pick[key][0]) or float(item.get(key, -1.0)) > float(pick[key][1])):
			return false
	if pick.has("windows"):
		for w: Array in pick["windows"]:
			if item.get("window") == Vector2i(int(w[0]), int(w[1])):
				return true
		return false
	return true


static func _waits(order: Dictionary, items: Array[Dictionary], chosen: Array[int]) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	out.resize(chosen.size())
	if order.is_empty() or chosen.is_empty():
		return out
	var from: Array = order.get("from", [0.5, 0.5])
	var low := INF
	var high := -INF
	for k in chosen.size():
		var item := items[chosen[k]]
		var at := Vector2(item["x"], item["y"])
		match String(order["by"]):
			"up": out[k] = -at.y
			"down": out[k] = at.y
			"left": out[k] = -at.x
			"right": out[k] = at.x
			"random": out[k] = fposmod(float(item["rand"]) * 91.7, 1.0)
			_:   # the picture is 9:16, so a ring is round
				out[k] = Vector2((at.x - float(from[0])) * 9.0 / 16.0, at.y - float(from[1])).length() * (-1.0 if order["by"] == "in" else 1.0)
		low = minf(low, out[k])
		high = maxf(high, out[k])
	for k in chosen.size():
		out[k] = pow((out[k] - low) / maxf(high - low, 0.0001), float(order.get("ease", 1.0))) * float(order.get("span", 0.3))
	return out
