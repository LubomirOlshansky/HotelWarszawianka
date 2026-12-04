extends SceneTree
## Zagłębie Kebabowe (scripts/zaglebie.gd, docs/design/zaglebie-kebabowe.md), headless, from
## data/dialogue.json and the committed map data (map/centrum.json):
##   1. the shops' data: five, unique ids and tags, every neon line drawable in the pixel font, a
##      sign for Kino Femina and for each shop in Storefronts.VENUES, no real brand on any sign;
##   2. the words: each shop has 2+ `kebab_vendor` lines under its tag and the welcome has 4+,
##      Polish and English, the Polish at most 70 characters, no real brand;
##   3. the places on the real map (F, 2026-12-03: the row is on Al. Jana Pawła II by Nowolipie, not
##      on Al. Solidarności): every shop's door and sign-only pavilion within ROW_R of the row, the
##      nearest named road to each is Al. Jana Pawła II, each sits 4 m or less in front of one of the
##      row's low pavilion outlines, the doors 15 m or more apart, each door within 25 m of a lane of
##      the lane graph, the map's own kebab poi in the row is replaced (no kiosk beside a pavilion),
##      the row within 250 m of Femina and Femina's sign on a building's wall within reach;
##   4. the pay rules: the Royal Set pays ×1.25, Stambuł ×1.25 at night only, the craft kebab ×1.6
##      when waited for and its fair time ×1.5 longer, Erdal's tip doubles, a stand of the map's own
##      pays as before;
##   5. Szlak Szpili: the trail completes on the fifth different shop once (repeats and a stand of the
##      map's own never complete it twice).
## Prints "check_zaglebie: OK (...)" or the problems (exit 1).
##   godot --headless --path game --script res://tools/check_zaglebie.gd

const Zaglebie := preload("res://scripts/zaglebie.gd")
const Storefronts := preload("res://scripts/storefronts.gd")
const PixelFont := preload("res://scripts/pixel_font.gd")
const LaneGraph := preload("res://scripts/lane_graph.gd")
const Fakes := preload("res://tools/fakes.gd")
const Notebook := preload("res://scripts/notebook.gd")
const BUBBLE := 70

var problems: Array[String] = []


func _initialize() -> void:
	_run()


func _expect(ok: bool, msg: String) -> void:
	if not ok:
		problems.append(msg)


func _run() -> void:
	await process_frame
	var digest := PackedStringArray()
	var dlg: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/dialogue.json"))
	var deny: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/brand_denylist.json"))
	_check_shops(deny, digest)
	_check_words(dlg, deny, digest)
	_check_rules(digest)
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://map/centrum.json"))
	var map := Fakes.FlatMap.new()
	root.add_child(map)
	_check_places(data, LaneGraph.new(data["graph"], map), digest)
	if problems.is_empty():
		print("check_zaglebie: OK (%s)" % " · ".join(digest))
		quit(0)
	else:
		for p in problems:
			print("  PROBLEM " + p)
		print("check_zaglebie: %d problems" % problems.size())
		quit(1)


static func _deny_hit(text: String, deny: Dictionary) -> String:
	var t := text.to_lower()
	for n: String in deny["names"]:
		if t.contains(n):
			return n
	return ""


func _check_shops(deny: Dictionary, digest: PackedStringArray) -> void:
	_expect(Zaglebie.SHOPS.size() == 5, "%d shops (want 5)" % Zaglebie.SHOPS.size())
	var ids := {}
	var tags := {}
	var crafts := 0
	var venues := Storefronts.VENUES
	_expect(venues.has(Zaglebie.FEMINA_ID), "no sign for Kino Femina")
	for s: Dictionary in Zaglebie.SHOPS:
		_expect(not ids.has(s["id"]) and not tags.has(s["tag"]), "duplicate shop %s" % s["id"])
		ids[s["id"]] = true
		tags[s["tag"]] = true
		crafts += 1 if bool(s.get("craft", false)) else 0
		_expect(venues.has(s["id"]), "shop %s has no sign in Storefronts.VENUES" % s["id"])
		var lines: Array = s["lines"]
		_expect(lines == (venues[s["id"]][0] if venues.has(s["id"]) else lines), "shop %s: the sign and zaglebie.gd differ" % s["id"])
		for l: String in lines + [s["board"]]:
			_expect(PixelFont.width(l) > 0 and _drawable(l), "shop %s: \"%s\" has a letter the pixel font lacks" % [s["id"], l])
			_expect(_deny_hit(l, deny) == "", "shop %s: a real name in \"%s\"" % [s["id"], l])
	_expect(crafts == 1, "%d craft shops (want 1)" % crafts)
	# The row's sign-only pavilions: their own ids, a sign each, drawable, no real brand.
	for s: Dictionary in Zaglebie.SIGNS:
		_expect(not ids.has(s["id"]), "duplicate sign %s" % s["id"])
		ids[s["id"]] = true
		_expect(venues.has(s["id"]) and venues[s["id"]][0] == s["lines"], "sign %s: missing or differs from Storefronts.VENUES" % s["id"])
		for l: String in s["lines"]:
			_expect(_drawable(l), "sign %s: \"%s\" has a letter the pixel font lacks" % [s["id"], l])
			_expect(_deny_hit(l, deny) == "", "sign %s: a real name in \"%s\"" % [s["id"], l])
	_expect(Zaglebie.SIGNS.size() >= 3, "%d sign-only pavilions (want 3+)" % Zaglebie.SIGNS.size())
	for l: String in venues[Zaglebie.FEMINA_ID][0]:
		_expect(_drawable(l), "Femina: \"%s\" has a letter the pixel font lacks" % l)
	digest.append("5 shops + %d signs + Femina, drawable, no brand" % Zaglebie.SIGNS.size())


static func _drawable(text: String) -> bool:
	for ch in text:
		if ch != " " and PixelFont.char_width(ch) == 0:
			return false
	return true


func _check_words(dlg: Dictionary, deny: Dictionary, digest: PackedStringArray) -> void:
	var n := 0
	for s: Dictionary in Zaglebie.SHOPS:
		var have := 0
		for l: Array in dlg.get("kebab_vendor", []):
			if l.size() > 2 and l[2] is Dictionary and l[2].get("only", "") == s["tag"]:
				have += 1
				n += 1
				_check_line(l, deny, "kebab_vendor/" + str(s["tag"]))
		_expect(have >= 2, "kebab_vendor: %d lines for %s (want 2+)" % [have, s["tag"]])
	var welcome := 0
	for l: Array in dlg.get("zaglebie", []):
		welcome += 1
		_check_line(l, deny, "zaglebie")
	_expect(welcome >= 4, "zaglebie: %d welcome lines (want 4+)" % welcome)
	digest.append("%d vendor lines + %d lore lines, PL ≤ %d, PL + EN" % [n, welcome, BUBBLE])


func _check_line(l: Array, deny: Dictionary, where: String) -> void:
	_expect(l.size() >= 2 and str(l[0]) != "" and str(l[1]) != "", "%s: a line without PL + EN" % where)
	_expect(str(l[0]).length() <= BUBBLE, "%s: %d characters: %s" % [where, str(l[0]).length(), l[0]])
	for k in mini(2, l.size()):
		var hit := _deny_hit(str(l[k]), deny)
		_expect(hit == "", "%s: a real name (%s) in \"%s\"" % [where, hit, l[k]])


func _check_rules(digest: PackedStringArray) -> void:
	_expect(is_equal_approx(Zaglebie.pay("zag_krol", false, false), 1.25), "Royal Set: ×%f" % Zaglebie.pay("zag_krol", false, false))
	_expect(is_equal_approx(Zaglebie.pay("zag_stambul", false, false), 1.0), "Stambuł by day should pay ×1")
	_expect(is_equal_approx(Zaglebie.pay("zag_stambul", true, false), 1.25), "Stambuł at night should pay ×1,25")
	_expect(is_equal_approx(Zaglebie.pay("zag_rozen", false, true), Zaglebie.CRAFT_PAY), "the craft kebab waited for pays ×%f" % Zaglebie.CRAFT_PAY)
	_expect(is_equal_approx(Zaglebie.pay("zag_rozen", false, false), 1.0), "the plain one from the craft shop pays ×1")
	_expect(is_equal_approx(Zaglebie.fair("zag_rozen", true), Zaglebie.CRAFT_FAIR), "the craft kebab cools slower")
	_expect(Zaglebie.fair("zag_pasza", false) < 1.0, "Pasza's kebab is the quick one (a shorter fair time)")
	_expect(is_equal_approx(Zaglebie.tip("zag_erdal"), 2.0) and is_equal_approx(Zaglebie.tip("zag_krol"), 1.0), "only Erdal's tip doubles")
	_expect(is_equal_approx(Zaglebie.pay("", true, false), 1.0) and is_equal_approx(Zaglebie.fair("", false), 1.0), "a stand of the map's own pays as before")
	# The trail.
	var saved := ""
	var done_at := -1
	var k := 0
	for tag in ["zag_krol", "zag_krol", "", "zag_stambul", "zag_pasza", "zag_erdal", "zag_rozen", "zag_rozen", "zag_krol"]:
		var r := Zaglebie.trail_add(saved, tag)
		saved = r[0]
		if bool(r[1]):
			_expect(done_at < 0, "the trail completed twice (at %d and %d)" % [done_at, k])
			done_at = k
		k += 1
	_expect(done_at == 6, "the trail completed at step %d (want 6, the fifth different shop)" % done_at)
	_expect(Zaglebie.trail_done(saved).size() == 5, "the trail holds %d shops (want 5)" % Zaglebie.trail_done(saved).size())
	digest.append("pay ×1.25 / night ×1.25 / craft ×%.1f, trail pays once" % Zaglebie.CRAFT_PAY)


func _check_places(data: Dictionary, g: LaneGraph, digest: PackedStringArray) -> void:
	var origin: Array = data["origin"]
	var femina := Zaglebie.femina_at(origin)
	var row := Zaglebie.row_at(origin)
	var pois := Zaglebie.extra_pois(origin)
	_expect(pois.size() == 5, "%d extra pois (want 5)" % pois.size())
	# The row's real pavilions: the low outlines (under 10 m) whose centre is within ROW_R of the row.
	var pavs: Array[PackedVector2Array] = []
	for b: Dictionary in data["buildings"]:
		var pts: Array = b["p"]
		var poly := PackedVector2Array()
		var mid := Vector2.ZERO
		for k in range(0, pts.size(), 2):
			poly.append(Vector2(float(pts[k]), float(pts[k + 1])))
			mid += poly[poly.size() - 1]
		mid /= float(poly.size())
		if float(b["h"]) < 10.0 and mid.distance_to(row) <= Zaglebie.ROW_R:
			pavs.append(poly)
	_expect(pavs.size() >= 8, "%d pavilion outlines by the row (want 8+): is ROW on the real row?" % pavs.size())
	var spots: Array = []  # [id, point, is a quest shop]
	for p: Dictionary in pois:
		spots.append([p["zag"], Vector2(float(p["x"]), float(p["z"])), true])
	for s: Dictionary in Zaglebie.SIGNS:
		spots.append([s["id"], Notebook.project(origin, float(s["ll"][0]), float(s["ll"][1])), false])
	var worst := 0.0
	var tight := INF
	var gap := 0.0
	for i in spots.size():
		var id := String(spots[i][0])
		var p: Vector2 = spots[i][1]
		worst = maxf(worst, p.distance_to(row))
		var road := _nearest_road(data, p)
		_expect(road == "Aleja Jana Pawła II", "%s: the nearest street is %s (want Aleja Jana Pawła II)" % [id, road])
		var front := INF
		for poly in pavs:
			front = minf(front, _poly_dist(poly, p))
		gap = maxf(gap, front)
		_expect(front <= 4.0, "%s: %.1f m from the row's pavilions (want 4 or less, in front of the glass)" % [id, front])
		if not bool(spots[i][2]):
			continue
		# The stand is on the pavement, never in a lane (it has no kiosk body: a car must not meet it).
		_expect(g.snap(p, 3.0).is_empty(), "shop %s: its door is within 3 m of a lane" % id)
		var hit: Array = g.snap(p, 25.0)
		_expect(not hit.is_empty(), "shop %s: no lane within 25 m of its door (%.0f, %.0f)" % [id, p.x, p.y])
		for j in range(i + 1, spots.size()):
			if bool(spots[j][2]):
				tight = minf(tight, p.distance_to(spots[j][1]))
	_expect(worst <= Zaglebie.ROW_R, "a shop is %.0f m from the row (want %.0f or less)" % [worst, Zaglebie.ROW_R])
	_expect(tight >= 15.0, "two shops %.0f m apart (want 15 or more)" % tight)
	_expect(row.distance_to(femina) <= 250.0, "the row is %.0f m from Femina (want 250 or less)" % row.distance_to(femina))
	# The map's own kebab pois: the one in the row is replaced, the rest of the city keeps theirs.
	var dropped := 0
	var kept := 0
	for p: Dictionary in data["pois"]:
		if String(p["k"]) != "kebab":
			continue
		if Zaglebie.replaces(origin, Vector2(float(p["x"]), float(p["z"]))):
			dropped += 1
		else:
			kept += 1
	_expect(dropped >= 1 and kept >= 10, "the map's kebab pois: %d replaced by the row, %d kept (want 1+ and 10+)" % [dropped, kept])
	# The neon fascias: each row sign aims at its own pavilion (venue_list), not at the address of
	# Nowolipie 17B behind the row (the first build of the row put six of eight on one wall there).
	var places: Array = []
	var table := Storefronts.zaglebie_table()
	for id: String in table:
		places.append(Storefronts.venue_place(origin, id, table[id]))
	var vs := Storefronts.venue_list(places, Storefronts.address_list(data["pois"]), g)
	var aims := {}
	var off := 0.0
	for v: Dictionary in vs:
		var id := String(v["id"])
		if id == Zaglebie.FEMINA_ID:
			continue
		var anchor: Vector2 = Storefronts.venue_place(origin, id, table[id])["at"]
		var bld: Vector2 = v["bld"]
		off = maxf(off, bld.distance_to(anchor))
		_expect(bld.distance_to(anchor) <= 6.0, "sign %s aims %.1f m from its pavilion (want 6 or less)" % [id, bld.distance_to(anchor)])
		var key := "%d,%d" % [roundi(bld.x), roundi(bld.y)]
		_expect(not aims.has(key), "signs %s and %s aim at the same wall" % [aims.get(key, ""), id])
		aims[key] = id
	_expect(aims.size() == 8, "%d row signs placed (want 8)" % aims.size())
	# Femina's pin is on a building's footprint or within 25 m of one.
	var near := INF
	for b: Dictionary in data["buildings"]:
		var pts: Array = b["p"]
		for k in range(0, pts.size(), 2):
			near = minf(near, femina.distance_to(Vector2(float(pts[k]), float(pts[k + 1]))))
	_expect(near <= 25.0, "Femina's pin is %.0f m from any building corner" % near)
	digest.append("%d signs aim at their own pavilions (≤ %.1f m)" % [aims.size(), off])
	digest.append("on Jana Pawła II: %d spots within %.0f m of the row, ≤ %.1f m from %d pavilions, shops ≥ %.0f m apart, on lanes, %d OSM stand replaced, Femina %.0f m" % [
			spots.size(), worst, gap, pavs.size(), tight, dropped, row.distance_to(femina)])


## The name of the named road whose centre line passes nearest `p`.
static func _nearest_road(data: Dictionary, p: Vector2) -> String:
	var best := INF
	var out := ""
	for r: Dictionary in data["roads"]:
		var name := String(r.get("name", ""))
		if name == "":
			continue
		var pts: Array = r["p"]
		for k in range(0, pts.size() - 2, 2):
			var q := Geometry2D.get_closest_point_to_segment(p, Vector2(pts[k], pts[k + 1]), Vector2(pts[k + 2], pts[k + 3]))
			var d := q.distance_to(p)
			if d < best:
				best = d
				out = name
	return out


## Distance from `p` to the outline `poly` (0 inside).
static func _poly_dist(poly: PackedVector2Array, p: Vector2) -> float:
	if Geometry2D.is_point_in_polygon(p, poly):
		return 0.0
	var best := INF
	for k in poly.size():
		var q := Geometry2D.get_closest_point_to_segment(p, poly[k], poly[(k + 1) % poly.size()])
		best = minf(best, q.distance_to(p))
	return best
