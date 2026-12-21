extends RefCounted
## Geometry and bounded pace comparisons for passive street challenges.

const MAX_MS := 3_600_000
const MAX_CM := 1_000_000
const MAX_KMH := 400


static func street_name(value: String) -> String:
	return " ".join(value.replace("\t", " ").replace("\n", " ").replace("\r", " ").split(" ", false))


static func eligible(g, e: int) -> bool:
	return e >= 0 and e < g.e_name.size() and not street_name(g.e_name[e]).is_empty() \
			and g.e_len[e] >= 120.0 and g.e_speed[e] >= 10.0 and g.e_cf[e] == 0 and g.e_bridge[e] == 0 \
			and g.e_dk[e] < 0 and g.e_tn[e] < 0 and g.e_access[e] == 0 and g.e_class[e] != 3 \
			and not g.closed_at(e, g.e_s0[e]) and not g.closed_at(e, g.e_s1[e])


static func signed_distance(g, e: int, s: float, p: Vector2) -> float:
	return (p - g.point_at(e, s)).dot(g.direction(e, s))


static func crossing(before: float, after: float) -> float:
	return clampf(-before / (after - before), 0.0, 1.0) if before < 0.0 and after >= 0.0 else -1.0


static func advance(g, e: int, p: Vector3, heading: Vector2, s: float) -> bool:
	var xz := Vector2(p.x, p.z)
	var d: Vector2 = g.direction(e, s)
	if not p.is_finite() or heading.dot(d) < 0.5 or absf(p.y - g.height(e, s)) > 1.25:
		return false
	var offset: float = (xz - g.point_at(e, s)).dot(Vector2(-d.y, d.x))
	var margin: float = g.e_lw[e] * 0.5 + 0.15
	return offset >= g.lane_offset(e, 0) - margin and offset <= g.lane_offset(e, g.e_lanes[e] - 1) + margin


static func time_to_beat(best: Dictionary, cm: int) -> int:
	return roundi(float(int(best.ms) * cm) / int(best.cm)) if not best.is_empty() else 0


static func better(ms: int, cm: int, best: Dictionary) -> bool:
	return best.is_empty() or ms * int(best.cm) < int(best.ms) * cm


static func speed_band(kmh: int, bands: Array) -> String:
	return "slow" if kmh < bands[0] else ("mid" if kmh < bands[1] else "fast")


static func whole(v: Variant, upper: int) -> bool:
	return (v is int or v is float) and is_finite(float(v)) and v >= 1 and v <= upper and v == floorf(float(v))


static func clean_saved(raw: Variant, allowed: Dictionary, limit: int, radar := false) -> Dictionary:
	var out := {}
	if not raw is Dictionary:
		return out
	var keys: PackedStringArray = []
	for key: Variant in raw:
		if key is String:
			keys.append(key)
	keys.sort()
	for key: String in keys:
		var id := key if radar else street_name(key)
		if not allowed.has(id):
			continue
		var row: Variant = raw[key]
		if radar and whole(row, MAX_KMH):
			out[id] = int(row)
		elif not radar and row is Dictionary and whole(row.get("ms"), MAX_MS) and whole(row.get("cm"), MAX_CM):
			if better(int(row.ms), int(row.cm), out.get(id, {})):
				out[id] = {"ms": int(row.ms), "cm": int(row.cm)}
		if out.size() == limit:
			break
	return out
