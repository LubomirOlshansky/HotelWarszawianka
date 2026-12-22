"""Street races R3 (docs/design/street-races.md): the racers' shortcuts ("skróty").

Finds straight cuts between two junctions of the lane graph that save a racer a long way round
by road (across a plaza, a forecourt, a car park, a lawn, a wide pavement) and that a car can
really drive: nothing in a 2.8 m wide corridor (buildings, landmarks, walls, fences, hedges,
platforms, steps, water, pitches, trees, lamps, parked cars, kiosks, shelters, columns, benches,
bins, bike stands, the park and street details and monuments of game/data), on the ground at both ends (no bridge or tunnel), no step in the terrain,
and not running along a road (that would be a wrong-way drive through oncoming cars).
Writes game/data/race_cuts.json: each cut as its two junctions' positions (so a re-bake that
moves node ids keeps them) and the metres it saves. rivals.gd loads it, snaps the ends to the
graph's nodes and gives each rival the share of cuts it knows (ladder.gd `cuts`).

Usage:
    python3 -I tools/race_cuts.py --classify [--report] [--cuts=game/data/race_cuts.json]
        [--map=game/map/centrum.json] [--out=game/data/race_cuts.json]
    python3 -I tools/race_cuts.py [--map=game/map/centrum.json] [--terrain=game/map/terrain.json]
        [--out=game/data/race_cuts.json] [--svg=build/race_cuts.svg]
Classify the committed cuts using the game’s driven curves and preserve their original knowledge.
The report uses the initialized Godot project to count the ladder's viable shortcuts.
Use the full bake with the terrain file when intentionally rebuilding the set of shortcuts.
"""
import heapq
import json
import math
import os
import subprocess
import sys
import tempfile
from collections import Counter

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
MIN_LEN = 22.0       # shorter: a junction curve does it already
MAX_LEN = 160.0      # longer: not a cut any more, a cross-country drive
SAVE_MIN = 30.0      # metres saved, at least
SAVE_RATIO = 1.5     # road distance at least this × the straight line
REACH = 900.0        # Dijkstra radius per junction (m)
HALF = 1.4           # half the corridor (car 1.8 m wide + a margin)
END_FREE = 7.0       # the first/last metres (the junction box) are not checked for small things
ON_ROAD_MAX = 0.3    # share of the cut lying on a road's carriageway
CROSS_MAX = 1        # carriageways crossed on the way (a cut over a whole junction web is not one)
STEP_MAX = 1.2       # terrain off the straight slope (m)
SLOPE_MAX = 0.1
CELL = 40.0
FOOT_ALONG = 12.0   # continuous metres inside the mapped footway
CURVE_STEP = 0.5    # maximum spacing using the cubic control polygon as a length bound
CURVE_PAD = 0.01    # covers the sagitta between curve samples within the widened corridor
FOOT_PARALLEL = math.cos(math.radians(20))
CUTS_PATH = os.path.join(ROOT, "game/data/race_cuts.json")
SURFACE_KEYS = ("paths", "ped_zones", "areas", "kerbs", "kerb_drops", "steps")
POINTS = {  # list: (stride, radius m)
	"trees3d": (6, 1.3), "lamps": (2, 0.35), "parked": (4, 2.5), "columns": (3, 0.9),
	"shelters": (3, 2.2), "benches": (3, 1.0), "bins": (3, 0.5), "bikes": (3, 1.1),
	"signals": (3, 0.35),
}
DATA_RADIUS = {"fountain": 5.0, "carousel": 5.0, "playground": 6.0, "gazebo": 3.5, "kiosk": 2.5,
	"stall": 2.0, "cafe": 3.0, "plaque": 0.4, "duck": 0.0, "swan": 0.0, "squirrel": 0.0, "peacock": 0.0}
BLOCK_AREAS = {"water", "pitch"}
BLOCK_LINES = {"wall", "fence", "hedge", "platform"}


def arg(name, default):
	for a in sys.argv[1:]:
		if a.startswith("--%s=" % name):
			return a.split("=", 1)[1]
	return default


def ring(flat):
	return [(flat[k], flat[k + 1]) for k in range(0, len(flat) - 1, 2)]


class Grid:
	def __init__(self):
		self.cells = {}

	def add_box(self, x0, z0, x1, z1, item):
		for i in range(int(math.floor(x0 / CELL)), int(math.floor(x1 / CELL)) + 1):
			for j in range(int(math.floor(z0 / CELL)), int(math.floor(z1 / CELL)) + 1):
				self.cells.setdefault((i, j), []).append(item)

	def near(self, x0, z0, x1, z1):
		seen = set()
		for i in range(int(math.floor(x0 / CELL)), int(math.floor(x1 / CELL)) + 1):
			for j in range(int(math.floor(z0 / CELL)), int(math.floor(z1 / CELL)) + 1):
				for it in self.cells.get((i, j), ()):
					if id(it) not in seen:
						seen.add(id(it))
						yield it


def inside(p, poly):
	x, z = p
	c = False
	n = len(poly)
	for k in range(n):
		x1, z1 = poly[k]
		x2, z2 = poly[(k + 1) % n]
		if (z1 > z) != (z2 > z) and x < (x2 - x1) * (z - z1) / (z2 - z1) + x1:
			c = not c
	return c


def seg_dist(p, a, b):
	ax, az = a
	bx, bz = b
	dx, dz = bx - ax, bz - az
	ll = dx * dx + dz * dz
	t = 0.0 if ll == 0 else max(0.0, min(1.0, ((p[0] - ax) * dx + (p[1] - az) * dz) / ll))
	return math.hypot(p[0] - ax - dx * t, p[1] - az - dz * t)


def seg_seg(a, b, c, d):
	def cross(o, p, q):
		return (p[0] - o[0]) * (q[1] - o[1]) - (p[1] - o[1]) * (q[0] - o[0])
	d1, d2 = cross(c, d, a), cross(c, d, b)
	d3, d4 = cross(a, b, c), cross(a, b, d)
	if ((d1 > 0) != (d2 > 0)) and ((d3 > 0) != (d4 > 0)):
		return 0.0
	return min(seg_dist(a, c, d), seg_dist(b, c, d), seg_dist(c, a, b), seg_dist(d, a, b))


def add_bounds(grid, points, margin, item):
	xs, zs = zip(*points)
	grid.add_box(min(xs) - margin, min(zs) - margin, max(xs) + margin, max(zs) + margin, item)


def merge_spans(spans):
	merged = []
	for start, end in sorted(spans):
		if merged and start <= merged[-1][1] + 1e-8:
			merged[-1][1] = max(end, merged[-1][1])
		else:
			merged.append([start, end])
	return merged


def dot(a, b):
	return a[0] * b[0] + a[1] * b[1]


def sub(a, b):
	return a[0] - b[0], a[1] - b[1]


def capsule_span(a, u, length, c, d, radius):
	"""Intersect a chord (metres on a + u*s) with the strip and round ends of a footway."""
	axis = sub(d, c)
	size = math.hypot(*axis)
	v = axis[0] / size, axis[1] / size
	across = -v[1], v[0]
	delta = sub(a, c)
	lo, hi = 0.0, length
	for normal, lower, upper in ((v, 0.0, size), (across, -radius, radius)):
		at, rate = dot(delta, normal), dot(u, normal)
		if abs(rate) < 1e-10:
			if not lower <= at <= upper:
				hi = -1.0
			continue
		enter, leave = sorted(((lower - at) / rate, (upper - at) / rate))
		lo, hi = max(lo, enter), min(hi, leave)
	spans = [(lo, hi)] if hi > lo else []
	for centre in (c, d):
		diff = sub(centre, a)
		mid = dot(diff, u)
		rise_sq = radius * radius - (diff[0] * u[1] - diff[1] * u[0]) ** 2
		if rise_sq > 0:
			reach = math.sqrt(rise_sq)
			lo, hi = max(0.0, mid - reach), min(length, mid + reach)
			if hi > lo:
				spans.append((lo, hi))
	return spans


def surface_rows(data, key):
	for row in data.get(key, []):
		if key == "kerb_drops":
			if row["k"] == "raised":
				yield row
			continue
		if key == "paths" and row["k"] not in ("foot", "zebra"):
			continue
		if key == "areas" and row["k"] != "plaza":
			continue
		if key in ("paths", "kerbs", "steps") and row.get("dk", -1) >= 0:
			continue
		if len(row["p"]) >= (6 if key in ("areas", "ped_zones") else 4):
			yield row


def fingerprint_rows(rows):
	# Match check_race_cuts.gd. Fold row lengths and ordered values at 0.1 mm precision.
	checksum = 0
	for row in rows:
		checksum = (checksum * 31 + len(row)) % 2147483647
		for value in row:
			checksum = (checksum * 31 + math.floor(value * 10000 + 0.5)) % 2147483647
	return [len(rows), checksum]


def source_fingerprint(data):
	graph = data["graph"]
	# Snapping, directed connectivity and lane geometry used by the Godot curve export.
	edges = [[e["a"], e["b"], e.get("cf", 0), int(e["k"] == "service"),
			  e["n"], e["lw"], e["o"], e["s0"], e["s1"]] + e["p"] for e in graph["edges"]]
	result = {"nodes": fingerprint_rows([graph["nodes"], graph["scc"]]), "edges": fingerprint_rows(edges)}
	for key in SURFACE_KEYS:
		rows = []
		for row in surface_rows(data, key):
			if key == "kerb_drops":
				rows.append([row["x"], row["z"]])
			elif key == "paths":
				rows.append([row["w"]] + row["p"])
			else:
				rows.append(row["p"])
		result[key] = fingerprint_rows(rows)
	return result


class CutSurfaces:
	def __init__(self, data):
		self.feet, self.zones, self.steps, self.kerbs = (Grid() for _ in range(4))
		for path in surface_rows(data, "paths"):
			half = path["w"] * 0.5
			pts = ring(path["p"])
			for c, d in zip(pts, pts[1:]):
				if c != d:
					add_bounds(self.feet, (c, d), half + HALF + CURVE_PAD, (c, d, half))
		for key in ("ped_zones", "areas"):
			for area in surface_rows(data, key):
				poly = ring(area["p"])
				add_bounds(self.zones, poly, HALF + CURVE_PAD, (key, poly))
		for key, grid in (("kerbs", self.kerbs), ("steps", self.steps)):
			for line in surface_rows(data, key):
				pts = ring(line["p"])
				for c, d in zip(pts, pts[1:]):
					add_bounds(grid, (c, d), HALF + CURVE_PAD, (c, d))
		self.raised = [(k["x"], k["z"]) for k in surface_rows(data, "kerb_drops")]

	def classify(self, curve, origin, direction):
		points = ring(curve)
		count = math.ceil(3.0 * max(math.dist(a, b) for a, b in zip(points, points[1:])) / CURVE_STEP)
		if count == 0:
			return "", [], False
		p, q, r, s = points
		a = p
		length = 0.0
		crossing, along = [], []
		kerb = False
		radius = HALF + CURVE_PAD
		for k in range(1, count + 1):
			t = k / count
			u = 1.0 - t
			b = tuple(u ** 3 * x + 3 * u * u * t * y + 3 * u * t * t * z + t ** 3 * w
					  for x, y, z, w in zip(p, q, r, s))
			delta = sub(b, a)
			step = math.hypot(*delta)
			if step == 0:
				continue
			tangent = delta[0] / step, delta[1] / step
			box = min(a[0], b[0]), min(a[1], b[1]), max(a[0], b[0]), max(a[1], b[1])
			for key, poly in self.zones.near(*box):
				if inside(a, poly) or inside(b, poly) or any(
					seg_seg(a, b, c, d) <= radius for c, d in zip(poly, poly[1:] + poly[:1])
				):
					return ("pedestrian zone" if key == "ped_zones" else "plaza"), [], False
			if any(seg_dist(p, a, b) <= radius for p in self.raised):
				return "raised kerb drop", [], False
			if any(seg_seg(a, b, c, d) < radius - 0.3 for c, d in self.steps.near(*box)):
				return "step", [], False
			projection, rate = dot(sub(a, origin), direction), dot(tangent, direction)
			for c, d, half in self.feet.near(*box):
				axis = sub(d, c)
				if abs(dot(tangent, axis)) >= FOOT_PARALLEL * math.hypot(*axis):
					along.extend((length + x, length + y) for x, y in capsule_span(a, tangent, step, c, d, half))
				for x, y in capsule_span(a, tangent, step, c, d, half + radius):
					crossing.append(sorted((projection + rate * x, projection + rate * y)))
			kerb = kerb or any(seg_seg(a, b, c, d) <= radius for c, d in self.kerbs.near(*box))
			length += step
			a = b
		if any(end - start >= FOOT_ALONG for start, end in merge_spans(along)):
			return "along footway", [], False
		return "", crossing, kerb


def driven_curves(map_path, rows):
	with tempfile.TemporaryDirectory() as temp:
		source = os.path.join(temp, "originals.json")
		output = os.path.join(temp, "curves.json")
		with open(source, "w", encoding="utf-8") as f:
			json.dump({"cuts": [row[:6] for row in rows]}, f)
		run_check("--export-curves", map_path, source, "--out=" + output)
		with open(output, encoding="utf-8") as f:
			return json.load(f)


def classify(data, rows, out_path, map_path):
	surfaces = CutSurfaces(data)
	if rows and len(rows[0]) == 5:
		rows = legacy_ids(data["graph"], rows)
	variants = driven_curves(map_path, rows)
	cuts, rejected = [], []
	counts = Counter()
	for row in sorted(rows, key=lambda c: c[5]):
		cut = row[:6]
		bake = variants.get(str(cut[5]))
		directions = []
		for way in range(2):
			if not bake or not bake[way]:
				reason = "no driven variant" if bake else "unmatched"
				directions.append(reason)
				counts[reason] += 1
				continue
			a, b = ring(bake[2])
			if way == 1:
				a, b = b, a
			size = math.dist(a, b)
			direction = tuple(v / size for v in sub(b, a))
			crossing = []
			touches_kerb = False
			for curve in bake[way]:
				reason, spans, kerb = surfaces.classify(curve, a, direction)
				if reason:
					break
				crossing.extend(spans)
				touches_kerb |= kerb
			if reason:
				directions.append(reason)
				counts[reason] += 1
			else:
				rounded = [(math.floor((x - CURVE_PAD) * 10000) / 10000,
							math.ceil((y + CURVE_PAD) * 10000) / 10000) for x, y in crossing]
				spans = [m for span in merge_spans(rounded) for m in span]
				directions.append(spans)
				counts["with footway spans" if spans else "without footway spans"] += 1
				counts["touching ordinary kerbs"] += touches_kerb
		(cuts if any(isinstance(way, list) for way in directions) else rejected).append(cut + [directions])
	with open(out_path, "w", encoding="utf-8") as f:
		note = ("Legacy racer cuts [ax, az, bx, bz, metres saved, original id, [A→B, B→A]]. Each direction has footway spans in snapped chord metres or a rejection reason. "
				"Rejected originals keep their reason in place of spans for the knowledge audit. "
				"Run tools/race_cuts.py --classify.")
		f.write('{"_note": ' + json.dumps(note) + ',\n')
		f.write('"source_fingerprint": ' + json.dumps(source_fingerprint(data)) + ',\n"cuts": [\n')
		f.write(",\n".join(json.dumps(c) for c in cuts))
		f.write('\n],\n"rejected": [\n')
		f.write(",\n".join(json.dumps(c) for c in rejected))
		f.write("\n]}\n")
	print(f"race_cuts: {len(rows)} legacy cuts, {len(cuts)} kept in at least one direction, {len(rejected)} unavailable both ways", flush=True)
	return counts, cuts


def legacy_ids(graph, rows):
	"""Assign the original Godot ids, which counted only cuts that snapped in the legacy map."""
	nodes = ring(graph["nodes"])
	exact = {tuple(round(v * 10) for v in p): i for i, p in enumerate(nodes)}
	adjacent, through = set(), set()
	for edge in graph["edges"]:
		if edge.get("cf", 0):
			continue
		ends = (edge["a"], edge["b"])
		adjacent.update(ends)
		if edge["k"] != "service":
			through.update(ends)
	core = Grid()
	for i, p in enumerate(nodes):
		if graph["scc"][i] and (i not in adjacent or i in through):
			add_bounds(core, (p,), 4.0, (i, p))

	def snap(p):
		i = exact.get(tuple(round(v * 10) for v in p))
		if i is not None:
			return i
		near = ((math.dist(p, at), n) for n, at in core.near(*p, *p))
		dist, i = min(near, default=(math.inf, -1))
		return i if dist <= 4.0 else -1

	matched, missed = [], []
	for row in rows:
		a, b = snap(row[:2]), snap(row[2:4])
		(missed if a < 0 or b < 0 or a == b else matched).append(row)
	# Unmatched chords had no id in the old runtime. Reserve ids for them after the matched
	# ones so they can recover on a later map bake without changing anyone else's knowledge.
	return [row + [i] for i, row in enumerate(matched + missed)]


def run_check(mode, map_path, cuts_path, *args):
	subprocess.run([os.environ.get("GODOT", "godot"), "--headless", "--path", os.path.join(ROOT, "game"),
					"--quit-after", "6000", "--script", "res://tools/check_race_cuts.gd", "--", "--nosave",
					mode, "--map=" + os.path.abspath(map_path), "--cuts=" + os.path.abspath(cuts_path), *args],
				   check=True)


def report(counts, map_path, out_path):
	print("  Directed results:")
	for reason in ("along footway", "pedestrian zone", "plaza", "raised kerb drop", "step",
				   "with footway spans", "without footway spans", "touching ordinary kerbs", "no driven variant", "unmatched"):
		print(f"  {reason}: {counts[reason]}")
	print("  Terrain was not re-verified in classify mode. The legacy slope and step pass was retained.")
	print("  Mapped pedestrian zones and plazas are excluded. Marszałkowska, LIM and de Gaulle busy bands use the live gate.", flush=True)
	run_check("--classify-report", map_path, out_path)


def main():
	map_path = arg("map", os.path.join(ROOT, "game/map/centrum.json"))
	data = json.load(open(map_path, encoding="utf-8"))
	if "--classify" in sys.argv:
		previous = json.load(open(arg("cuts", CUTS_PATH), encoding="utf-8"))
		rows = previous["cuts"] + previous.get("rejected", [])
		out_path = arg("out", CUTS_PATH)
		counts, _ = classify(data, rows, out_path, map_path)
		if "--report" in sys.argv:
			report(counts, map_path, out_path)
		return
	terrain_path = arg("terrain", os.path.join(ROOT, "game/map/terrain.json"))
	if not os.path.exists(terrain_path):
		sys.exit("race_cuts: terrain is required for a full bake. Use --classify for the committed cuts.")
	terrain = json.load(open(terrain_path, encoding="utf-8"))
	g = data["graph"]
	flat = g["nodes"]
	nodes = [(flat[k], flat[k + 1]) for k in range(0, len(flat) - 1, 2)]
	scc = g["scc"]
	out = [[] for _ in nodes]
	bad = set()  # junctions on a bridge or in a tunnel
	for e in g["edges"]:
		p = e["p"]
		length = sum(math.hypot(p[k + 2] - p[k], p[k + 3] - p[k + 1]) for k in range(0, len(p) - 3, 2))
		if e.get("br", 0) or e.get("tn", -1) >= 0:
			bad.add(e["a"])
			bad.add(e["b"])
		if e.get("tn", -1) >= 0 or e.get("cf", 0):
			continue
		out[e["a"]].append((e["b"], length))

	def height(x, z):
		fx = (x - terrain["x0"]) / terrain["step"]
		fz = (z - terrain["z0"]) / terrain["step"]
		i = max(0, min(terrain["nx"] - 2, int(fx)))
		j = max(0, min(terrain["nz"] - 2, int(fz)))
		u, v = max(0.0, min(1.0, fx - i)), max(0.0, min(1.0, fz - j))
		h = terrain["h"]
		nx = terrain["nx"]
		a, b = h[j * nx + i], h[j * nx + i + 1]
		c, d = h[(j + 1) * nx + i], h[(j + 1) * nx + i + 1]
		return (a * (1 - u) + b * u) * (1 - v) + (c * (1 - u) + d * u) * v

	polys = Grid()
	for b in data["buildings"] + data["landmarks"]:
		r = ring(b["p"])
		if len(r) >= 3:
			xs, zs = [q[0] for q in r], [q[1] for q in r]
			polys.add_box(min(xs), min(zs), max(xs), max(zs), r)
	for a in data["areas"]:
		if a["k"] in BLOCK_AREAS:
			r = ring(a["p"])
			xs, zs = [q[0] for q in r], [q[1] for q in r]
			polys.add_box(min(xs), min(zs), max(xs), max(zs), r)
	lines = Grid()
	segs = []
	for l in data["lines"]:
		if l["k"] in BLOCK_LINES:
			segs.append(ring(l["p"]))
	for key in ("walls", "steps", "rails", "platforms"):
		for l in data.get(key, []):
			segs.append(ring(l["p"]))
	for r in segs:
		for k in range(len(r) - 1):
			a, b = r[k], r[k + 1]
			lines.add_box(min(a[0], b[0]), min(a[1], b[1]), max(a[0], b[0]), max(a[1], b[1]), (a, b))
	points = Grid()
	for key, (stride, rad) in POINTS.items():
		arr = data.get(key, [])
		for k in range(0, len(arr) - 1, stride):
			x, z = arr[k], arr[k + 1]
			points.add_box(x - rad, z - rad, x + rad, z + rad, (x, z, rad))
	# The hand-placed props from game/data (park and street details, monuments): [kind, x, z, ...].
	for name in ("park_details", "street_details", "monuments"):
		path = os.path.join(ROOT, "game/data/%s.json" % name)
		if not os.path.exists(path):
			continue
		for it in json.load(open(path)).get("items", []):
			rad = DATA_RADIUS.get(it[0], 1.5)
			points.add_box(it[1] - rad, it[2] - rad, it[1] + rad, it[2] + rad, (it[1], it[2], rad))
	roads = Grid()
	for r in data["roads"]:
		pr = ring(r["p"])
		w = float(r.get("w", 6.0)) * 0.5
		for k in range(len(pr) - 1):
			a, b = pr[k], pr[k + 1]
			roads.add_box(min(a[0], b[0]) - w, min(a[1], b[1]) - w, max(a[0], b[0]) + w, max(a[1], b[1]) + w, (a, b, w))

	def clear(a, b):
		"""Why the corridor a-b is blocked, or ''."""
		ax, az = a
		bx, bz = b
		L = math.hypot(bx - ax, bz - az)
		ux, uz = (bx - ax) / L, (bz - az) / L
		nx, nz = -uz, ux
		x0, z0 = min(ax, bx) - HALF - 3, min(az, bz) - HALF - 3
		x1, z1 = max(ax, bx) + HALF + 3, max(az, bz) + HALF + 3
		ha, hb = height(ax, az), height(bx, bz)
		if abs(hb - ha) / L > SLOPE_MAX:
			return "slope"
		near_polys = list(polys.near(x0, z0, x1, z1))
		near_lines = list(lines.near(x0, z0, x1, z1))
		near_points = list(points.near(x0, z0, x1, z1))
		near_roads = list(roads.near(x0, z0, x1, z1))
		on_road = 0
		samples = 0
		crossings = 0
		was_on = False
		s = 0.0
		while s <= L:
			cx, cz = ax + ux * s, az + uz * s
			if abs(height(cx, cz) - (ha + (hb - ha) * s / L)) > STEP_MAX:
				return "step"
			for o in (-HALF, 0.0, HALF):
				q = (cx + nx * o, cz + nz * o)
				for poly in near_polys:
					if inside(q, poly):
						return "building"
			if END_FREE <= s <= L - END_FREE:
				samples += 1
				on = False
				for (a2, b2, w) in near_roads:
					if seg_dist((cx, cz), a2, b2) < w - 0.5:
						on = True
						break
				if on:
					on_road += 1
					if not was_on:
						crossings += 1
				was_on = on
			s += 1.0
		if samples and on_road / samples > ON_ROAD_MAX:
			return "road"
		if crossings > CROSS_MAX:
			return "crossings"
		for (c, d) in near_lines:
			if seg_seg(a, b, c, d) < HALF - 0.3:
				return "line"
		for (x, z, rad) in near_points:
			t = (x - ax) * ux + (z - az) * uz
			if t < END_FREE or t > L - END_FREE:
				continue
			if seg_dist((x, z), a, b) < rad + HALF - 0.3:
				return "object"
		return ""

	ngrid = {}
	for i, p in enumerate(nodes):
		ngrid.setdefault((int(math.floor(p[0] / MAX_LEN)), int(math.floor(p[1] / MAX_LEN))), []).append(i)
	pairs = {}
	why = {}
	for a, pa in enumerate(nodes):
		if a in bad or not scc[a] or not out[a]:
			continue
		near = []
		ci, cj = int(math.floor(pa[0] / MAX_LEN)), int(math.floor(pa[1] / MAX_LEN))
		for i in (ci - 1, ci, ci + 1):
			for j in (cj - 1, cj, cj + 1):
				for b in ngrid.get((i, j), ()):
					if b != a and b not in bad and scc[b]:
						L = math.hypot(nodes[b][0] - pa[0], nodes[b][1] - pa[1])
						if MIN_LEN <= L <= MAX_LEN:
							near.append((b, L))
		if not near:
			continue
		dist = {a: 0.0}
		heap = [(0.0, a)]
		while heap:
			d, n = heapq.heappop(heap)
			if d > dist.get(n, math.inf) or d > REACH:
				continue
			for m, w in out[n]:
				nd = d + w
				if nd < dist.get(m, math.inf):
					dist[m] = nd
					heapq.heappush(heap, (nd, m))
		for b, L in near:
			road = dist.get(b, REACH * 1.5)
			save = road - L
			if road >= L * SAVE_RATIO and save >= SAVE_MIN:
				key = (min(a, b), max(a, b))
				pairs[key] = max(pairs.get(key, 0.0), save)
	cuts = []
	for (a, b), save in sorted(pairs.items(), key=lambda kv: -kv[1]):
		w = clear(nodes[a], nodes[b])
		why[w or "ok"] = why.get(w or "ok", 0) + 1
		if not w:
			cuts.append([round(nodes[a][0], 1), round(nodes[a][1], 1), round(nodes[b][0], 1), round(nodes[b][1], 1), round(save)])
	cuts.sort(key=lambda c: (c[0], c[1], c[2], c[3]))
	out_path = arg("out", CUTS_PATH)
	_, cuts = classify(data, cuts, out_path, map_path)
	print("race_cuts: %d candidate pairs, %d clear -> %s; rejected: %s" % (len(pairs), len(cuts), os.path.relpath(out_path, ROOT),
			", ".join("%s %d" % (k, v) for k, v in sorted(why.items()) if k != "ok")))
	svg = arg("svg", "")
	if svg:
		x0, z0, x1, z1 = data["bounds"]
		with open(svg, "w") as f:
			f.write('<svg xmlns="http://www.w3.org/2000/svg" viewBox="%f %f %f %f" style="background:#111">' % (x0, z0, x1 - x0, z1 - z0))
			for e in g["edges"]:
				p = e["p"]
				f.write('<polyline fill="none" stroke="#555" stroke-width="3" points="%s"/>' % " ".join("%.0f,%.0f" % (p[k], p[k + 1]) for k in range(0, len(p) - 1, 2)))
			for c in cuts:
				f.write('<line x1="%s" y1="%s" x2="%s" y2="%s" stroke="#ff4fd8" stroke-width="5"/>' % tuple(c[:4]))
			f.write("</svg>")


if __name__ == "__main__":
	main()
