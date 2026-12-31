"""Picks where the street name plates stand at the main junctions, from the whole map.

usage: python3 -I tools/pick_street_plates.py [--write]

Reads game/map/centrum.json and, with --write, writes game/data/street_plates.json (drawn by
game/scripts/street_plates.gd on both city paths, where the sectors' own data would not reach
across a junction). Without --write it prints the rows.

Each junction of JUNCTIONS takes two poles, one for each way the main street is driven: on the
near right corner, out past every carriageway of both streets, off the tram track and the cycle
way, clear of houses, lamps, signals and tree crowns (the plates reach 2 m from the pole), and where
the fewest crowns stand between it and the driver.
"""
import json
import math
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
MAP = ROOT / "game/map/centrum.json"
OUT = ROOT / "game/data/street_plates.json"

# (main street, side street, rough x, rough z): the map's names. The first ten are on the first
# drive (the start on Marszałkowska, north, then Świętokrzyska to the first delivery).
JUNCTIONS = [
	("Marszałkowska", "Świętokrzyska", -1056, -134),
	("Marszałkowska", "Henryka Sienkiewicza", -981, 42),
	("Marszałkowska", "Aleje Jerozolimskie", -836, 461),
	("Marszałkowska", "Nowogrodzka", -796, 567),
	("Marszałkowska", "Królewska", -1180, -467),
	("Świętokrzyska", "Emilii Plater", -1480, 7),
	("Świętokrzyska", "Raoula Wallenberga", -1329, -49),
	("Świętokrzyska", "Szkolna", -966, -163),
	("Świętokrzyska", "Jasna", -897, -185),
	("Świętokrzyska", "Mazowiecka", -731, -236),
	("Marszałkowska", "Żurawia", -759, 672),
	("Marszałkowska", "Hoża", -687, 865),
	("Marszałkowska", "Wilcza", -627, 1029),
	("Marszałkowska", "Piękna", -544, 1195),
	("Marszałkowska", "Wspólna", -725, 766),
	("Świętokrzyska", "Nowy Świat", -413, -334),
	("Świętokrzyska", "Tadeusza Czackiego", -593, -279),
	("Aleje Jerozolimskie", "Krucza", -600, 380),
	("Aleje Jerozolimskie", "Nowy Świat", -200, 280),
	("Aleje Jerozolimskie", "Emilii Plater", -1150, 600),
	("Aleje Jerozolimskie", "Aleja Jana Pawła II", -1550, 700),
	("Aleja Jana Pawła II", "Świętokrzyska", -1750, 100),
	("Aleja Jana Pawła II", "Złota", -1600, 400),
	("Aleja Jana Pawła II", "Grzybowska", -1850, -250),
	("Krakowskie Przedmieście", "Królewska", -600, -800),
	("Aleje Jerozolimskie", "Bracka", -450, 330),
	("Marszałkowska", "Koszykowa", -511, 1301),
	("Aleje Ujazdowskie", "Piękna", -100, 1150),
]
# What the plate says where it is not the map's name: first names dropped as on the real plates.
SHOWN = {
	"Aleje Jerozolimskie": "al. Jerozolimskie",
	"Aleja Jana Pawła II": "al. Jana Pawła II",
	"Aleje Ujazdowskie": "al. Ujazdowskie",
	"Henryka Sienkiewicza": "Sienkiewicza",
	"Tadeusza Czackiego": "Czackiego",
	"Raoula Wallenberga": "Wallenberga",
}
CLEAR = 2.2  # a pole this far from walls, trunks, lamps and signals: its plates reach that far
NEAR = 120.0  # how far from the rough point a junction may be


def seg_dist(p, a, b):
	ax, az = b[0] - a[0], b[1] - a[1]
	ll = ax * ax + az * az
	t = 0.0 if ll == 0 else max(0.0, min(1.0, ((p[0] - a[0]) * ax + (p[1] - a[1]) * az) / ll))
	return math.hypot(p[0] - a[0] - ax * t, p[1] - a[1] - az * t)


def cross(a, b, c, e):
	rx, rz, sx, sz = b[0] - a[0], b[1] - a[1], e[0] - c[0], e[1] - c[1]
	den = rx * sz - rz * sx
	if abs(den) < 1e-9:
		return None
	t = ((c[0] - a[0]) * sz - (c[1] - a[1]) * sx) / den
	u = ((c[0] - a[0]) * rz - (c[1] - a[1]) * rx) / den
	if -0.02 <= t <= 1.02 and -0.02 <= u <= 1.02:
		return (a[0] + t * rx, a[1] + t * rz)
	return None


def inside(p, poly):
	hit = False
	for i in range(len(poly)):
		a, b = poly[i], poly[i - 1]
		if (a[1] > p[1]) != (b[1] > p[1]) and p[0] < (b[0] - a[0]) * (p[1] - a[1]) / (b[1] - a[1]) + a[0]:
			hit = not hit
	return hit


def pairs(flat):
	return [(flat[i], flat[i + 1]) for i in range(0, len(flat) - 1, 2)]


class Map:
	def __init__(self, data):
		self.named = {}  # name -> [(a, b)]
		self.keep = []  # (a, b, clearance) a pole may not come closer to
		for r in data["roads"]:
			pts = pairs(r["p"])
			half = r.get("w", 6.0) * 0.5
			for a, b in zip(pts, pts[1:]):
				if not r.get("tunnel") and not r.get("bridge"):
					self.keep.append((a, b, half + 1.0))
					if r.get("name") and r.get("w", 6.0) >= 5.0:
						self.named.setdefault(r["name"], []).append((a, b))
		for p in data["paths"]:
			if str(p.get("k", "")).startswith("cycle"):
				pts = pairs(p["p"])
				self.keep += [(a, b, p.get("w", 2.0) * 0.5 + 0.3) for a, b in zip(pts, pts[1:])]
		for t in data["trams"]:
			pts = pairs(t["p"])
			self.keep += [(a, b, 2.0) for a, b in zip(pts, pts[1:])]
		self.houses = []
		for b in data["buildings"]:
			q = pairs(b["p"])
			if len(q) >= 3:
				xs, zs = [v[0] for v in q], [v[1] for v in q]
				self.houses.append((min(xs), min(zs), max(xs), max(zs), q))
		t = data.get("trees3d", [])
		self.trees = [(t[i], t[i + 1], t[i + 4]) for i in range(0, len(t) - 5, 6)]
		# The places' own trees, rows of [x, z, ..., ..., crown radius] or bare [x, z].
		for key, value in data.items():
			if "_trees" in key and isinstance(value, list):
				self.trees += [(v[0], v[1], v[4] if len(v) > 4 else 2.5) for v in value
						if isinstance(v, list) and len(v) >= 2]
		self.posts = [q for key in ("lamps", "signals") for q in pairs(data.get(key, []))]

	def junction(self, main, side, x, z):
		found = []
		for a, b in self.named.get(main, []):
			if seg_dist((x, z), a, b) > NEAR + 60:
				continue
			for c, e in self.named.get(side, []):
				q = cross(a, b, c, e)
				if q and math.dist(q, (x, z)) <= NEAR:
					found.append(q)
		if not found:
			return None
		# The crossing points within 45 m of the one nearest the rough spot: one junction.
		first = min(found, key=lambda q: math.dist(q, (x, z)))
		own = [q for q in found if math.dist(q, first) < 45.0]
		return (sum(q[0] for q in own) / len(own), sum(q[1] for q in own) / len(own))

	def direction(self, name, at):
		a, b = min(self.named[name], key=lambda s: seg_dist(at, *s) - 0.01 * math.dist(*s))
		n = math.dist(a, b)
		return ((b[0] - a[0]) / n, (b[1] - a[1]) / n)

	def corner(self, j, heading, main, side, placed):
		hx, hz = heading
		rx, rz = -hz, hx
		local = lambda segs: [s for s in segs if seg_dist(j, *s) < 90.0]
		keep = [k for k in self.keep if seg_dist(j, k[0], k[1]) < 90.0]
		mains, sides = local(self.named[main]), local(self.named[side])
		houses = [h for h in self.houses if h[0] - 90 < j[0] < h[2] + 90 and h[1] - 90 < j[1] < h[3] + 90]
		posts = [p for p in self.posts if math.dist(p, j) < 90.0]
		trees = [t for t in self.trees if math.dist(t[:2], j) < 100.0]
		options = []
		for bi in range(4, 90):
			back = bi * 0.5
			for si in range(2, 60):
				right = si * 0.5
				p = (j[0] - hx * back + rx * right, j[1] - hz * back + rz * right)
				options.append((back + right * 1.2, back, right, p))
		options.sort()
		best = None
		for cost, back, right, p in options:
			if best and cost >= best[0]:
				break
			if any(seg_dist(p, a, b) < c for a, b, c in keep):
				continue
			# past the last carriageway of each street: nothing of the main one further right,
			# nothing of the side one further back towards the driver
			east = (p[0] + rx * 14.0, p[1] + rz * 14.0)
			before = (p[0] - hx * 14.0, p[1] - hz * 14.0)
			if any(cross(p, east, a, b) for a, b in mains) or any(cross(p, before, a, b) for a, b in sides):
				continue
			if any(h[0] - CLEAR < p[0] < h[2] + CLEAR and h[1] - CLEAR < p[1] < h[3] + CLEAR
					and (inside(p, h[4]) or min(seg_dist(p, h[4][i - 1], h[4][i]) for i in range(len(h[4]))) < CLEAR)
					for h in houses):
				continue
			if any(math.dist(p, t[:2]) < max(CLEAR, t[2] + 1.0) for t in trees):
				continue
			if any(math.dist(p, q) < CLEAR for q in posts) or any(math.dist(p, q) < 12.0 for q in placed):
				continue
			# the crowns between the driver, 28 m short of the pole in the right-hand lane, and it
			eye = (p[0] - hx * 28.0 - rx * min(right, 6.0), p[1] - hz * 28.0 - rz * min(right, 6.0))
			hidden = sum(1 for t in trees if seg_dist((t[0], t[1]), eye, p) < t[2] * 0.8)
			total = cost + hidden * 6.0
			if best is None or total < best[0]:
				best = (total, p)
		return best[1] if best else None


def rows(data):
	m = Map(data)
	out, placed, missing = [], [], []
	for main, side, x, z in JUNCTIONS:
		j = m.junction(main, side, x, z) if main in m.named and side in m.named else None
		if j is None:
			missing.append("%s / %s: no junction" % (main, side))
			continue
		d = m.direction(main, j)
		for way in (1.0, -1.0):
			at = m.corner(j, (d[0] * way, d[1] * way), main, side, placed)
			if at is None:
				missing.append("%s / %s: no clear corner" % (main, side))
				continue
			placed.append(at)
			out.append({"at": [round(at[0], 1), round(at[1], 1)], "dir": [round(d[0], 3), round(d[1], 3)],
					"along": SHOWN.get(main, main), "across": SHOWN.get(side, side)})
	return out, missing


def main():
	out, missing = rows(json.loads(MAP.read_text(encoding="utf-8")))
	text = "{\"plates\": [\n" + ",\n".join(json.dumps(r, ensure_ascii=False) for r in out) + "\n]}\n"
	if "--write" in sys.argv[1:]:
		OUT.write_text(text, encoding="utf-8")
	else:
		print(text)
	for line in missing:
		print(line, file=sys.stderr)
	print("pick_street_plates: %d poles" % len(out), file=sys.stderr)


if __name__ == "__main__":
	main()
