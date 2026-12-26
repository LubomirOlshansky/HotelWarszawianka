#!/usr/bin/env python3 -I
"""The 19. Dzielnica estate as houses: every mapped part near it, grouped into the real houses.

Usage:
  python3 -I tools/d19_footprints.py                  # markdown table of houses and their parts
  python3 -I tools/d19_footprints.py --svg=FILE.svg   # also a plan: houses coloured, parts
                                                      # outside the D19_ESTATE rings in red
  python3 -I tools/d19_footprints.py --json=FILE.json # house -> part indices (the explicit list)
  python3 -I tools/d19_footprints.py --check          # wola.gd's D19_HOUSES against the map (exit 0/1)

Why (F's wave 1, 2026-12-20): wola.gd used to take every part of game/map/centrum.json whose *centre*
lay inside the D19_ESTATE polygon, which missed parts of the estate and took a retail pavilion that is
not (5619). This tool lists parts by index so a house is named by its parts; since 2026-12-22 wola.gd's
D19_HOUSES holds that list and the polygon is only the ground the site clears. `--check` proves each
listed part is still that building in the map, is found by one building only, lies in the site's rings
and not in Asbud's or Kolejowa 43's, and that the rings clear nothing the list leaves out.

A *house* here is a group of parts that touch (an outline vertex within 0.4 m of another part's
edge): a podium and the blocks standing on it are one house. Standard library only; reads
game/map/centrum.json (derived, a fresh clone runs tools/setup_map.sh) and the polygon constants of
game/scripts/landmarks/wola.gd, so it cannot drift from the game.
"""
import json
import math
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
# The box scanned: the estate with a margin (game metres, +x east, +z south).
BOX = (-3130.0, 620.0, -2690.0, 960.0)
TOUCH = 0.4


def zone(name):
	"""A `const NAME := [Vector2(x, z), ...]` polygon of wola.gd, as [(x, z), ...]."""
	src = (ROOT / "game" / "scripts" / "landmarks" / "wola.gd").read_text()
	m = re.search(r"const %s := \[(.*?)\]\n" % name, src, re.S)
	return [(float(a), float(b)) for a, b in re.findall(r"Vector2\(\s*(-?[\d.]+),\s*(-?[\d.]+)\)", m.group(1))]


def inside(pt, poly):
	x, z = pt
	hit = False
	for i in range(len(poly)):
		(x0, z0), (x1, z1) = poly[i], poly[(i + 1) % len(poly)]
		if (z0 > z) != (z1 > z) and x < (x1 - x0) * (z - z0) / (z1 - z0) + x0:
			hit = not hit
	return hit


def seg_dist(p, a, b):
	dx, dz = b[0] - a[0], b[1] - a[1]
	n = dx * dx + dz * dz
	t = 0.0 if n == 0 else max(0.0, min(1.0, ((p[0] - a[0]) * dx + (p[1] - a[1]) * dz) / n))
	return math.hypot(p[0] - a[0] - t * dx, p[1] - a[1] - t * dz)


def touches(p, q):
	for src, dst in ((p, q), (q, p)):
		for v in src:
			for i in range(len(dst)):
				if seg_dist(v, dst[i], dst[(i + 1) % len(dst)]) < TOUCH:
					return True
	return False


def area(pts):
	return abs(sum(pts[i][0] * pts[(i + 1) % len(pts)][1] - pts[(i + 1) % len(pts)][0] * pts[i][1]
		for i in range(len(pts)))) / 2.0


def load():
	data = json.loads((ROOT / "game" / "map" / "centrum.json").read_text())
	est, est_ne, asb = zone("D19_ESTATE"), zone("D19_ESTATE_NE"), zone("ASBUD_ZONE")
	parts = []
	for i, b in enumerate(data["buildings"]):
		raw = b["p"]
		pts = list(zip(raw[0::2], raw[1::2]))
		if len(pts) < 3:
			continue
		c = (sum(p[0] for p in pts) / len(pts), sum(p[1] for p in pts) / len(pts))
		if not (BOX[0] <= c[0] <= BOX[2] and BOX[1] <= c[1] <= BOX[3]):
			continue
		parts.append({"i": i, "pts": pts, "c": c, "h": b["h"], "kind": b["kind"], "name": b.get("name", ""),
			"area": area(pts), "d19": inside(c, est) or inside(c, est_ne), "asbud": inside(c, asb)})
	return parts


def check():
	"""Problems of wola.gd's D19_HOUSES against the map, as lines."""
	src = (ROOT / "game" / "scripts" / "landmarks" / "wola.gd").read_text()
	table = re.search(r"const D19_HOUSES := \{(.*?)\n\}\n", src, re.S).group(1)
	listed = [(int(i), float(x), float(z), float(h)) for i, x, z, h in
		re.findall(r"\[(\d+), Vector2\((-?[\d.]+), (-?[\d.]+)\), ([\d.]+)\]", table)]
	data = json.loads((ROOT / "game" / "map" / "centrum.json").read_text())["buildings"]
	at = {}
	for i, b in enumerate(data):
		if len(b["p"]) >= 6:
			at.setdefault((round(b["p"][0] * 10), round(b["p"][1] * 10), round(b["h"] * 10)), []).append(i)
	rings, others = [zone("D19_ESTATE"), zone("D19_ESTATE_NE")], [zone("ASBUD_ZONE"), zone("K43_ZONE")]
	out = []
	if len({e[0] for e in listed}) != len(listed):
		out.append("a part is listed twice")
	for i, x, z, h in listed:
		found = at.get((round(x * 10), round(z * 10), round(h * 10)), [])
		if found != [i]:
			out.append("part %d: its first point and height find %s" % (i, found or "nothing"))
	mine = {e[0] for e in listed}
	for i, b in enumerate(data):
		pts = list(zip(b["p"][0::2], b["p"][1::2]))
		if len(pts) < 3:
			continue
		c = (sum(p[0] for p in pts) / len(pts), sum(p[1] for p in pts) / len(pts))
		cleared = any(inside(c, r) for r in rings)
		if i in mine and not cleared:
			out.append("part %d lies outside the site's rings: it would be built twice" % i)
		if i in mine and any(inside(c, r) for r in others):
			out.append("part %d lies in Asbud's or Kolejowa 43's zone: it would be built twice" % i)
		# under 4 m2 `_d19_blocks` draws nothing (12013 and 12014, two 2 m2 canopies)
		if i not in mine and cleared and area(pts) >= 4.0:
			out.append("part %d is cleared by the rings but not listed: it would vanish" % i)
	print("d19_footprints: %d parts listed, %d problems" % (len(listed), len(out)))
	return out


TALL = 10.0   # parts from this height up are the houses; lower parts are podiums shared between them


def houses(parts):
	"""Houses = touching groups of tall parts (a block and its set-back top floors). Each low part
	(podium, shop, canopy) is attached to every house it touches: `shared` when that is several."""
	tall = [q for q in parts if q["h"] >= TALL]
	low = [q for q in parts if q["h"] < TALL]
	groups = cluster(tall)
	for q in low:
		q["on"] = [n for n, g in enumerate(groups) if any(touches(q["pts"], t["pts"]) or inside(t["c"], q["pts"]) for t in g)]
	return groups


def cluster(parts):
	parent = list(range(len(parts)))

	def find(a):
		while parent[a] != a:
			parent[a] = parent[parent[a]]
			a = parent[a]
		return a
	boxes = [(min(p[0] for p in q["pts"]), min(p[1] for p in q["pts"]), max(p[0] for p in q["pts"]), max(p[1] for p in q["pts"])) for q in parts]
	for a in range(len(parts)):
		for b in range(a + 1, len(parts)):
			x, y = boxes[a], boxes[b]
			if x[2] + TOUCH < y[0] or y[2] + TOUCH < x[0] or x[3] + TOUCH < y[1] or y[3] + TOUCH < x[1]:
				continue
			if touches(parts[a]["pts"], parts[b]["pts"]):
				parent[find(a)] = find(b)
	groups = {}
	for k, q in enumerate(parts):
		groups.setdefault(find(k), []).append(q)
	return sorted(groups.values(), key=lambda g: (round(sum(q["c"][1] for q in g) / len(g) / 60), sum(q["c"][0] for q in g) / len(g)))


def main():
	args = sys.argv[1:]
	if "--check" in args:
		problems = check()
		print("\n".join(problems) if problems else "d19_footprints: OK")
		sys.exit(1 if problems else 0)
	parts = load()
	hs = houses(parts)
	low = [q for q in parts if q["h"] < TALL]

	def flag(q):
		return "yes" if q["d19"] else ("ASBUD zone" if q["asbud"] else "NO")
	rows = ["| house | tall parts (index: h m, area m2) | podiums it stands on (index) | centre | in the site's rings | note |", "| --- | --- | --- | --- | --- | --- |"]
	listing = {}
	for n, g in enumerate(hs):
		g.sort(key=lambda q: -q["h"])
		cx = sum(q["c"][0] for q in g) / len(g)
		cz = sum(q["c"][1] for q in g) / len(g)
		fl = {flag(q) for q in g}
		pods = [q for q in low if n in q.get("on", []) and q["area"] >= 40]
		note = "split by the polygon" if len(fl) > 1 else ("missed" if fl == {"NO"} else "")
		hid = "H%02d" % (n + 1)
		listing[hid] = {"tall": [q["i"] for q in g], "podiums": [q["i"] for q in pods]}
		rows.append("| %s | %s | %s | %.0f, %.0f | %s | %s |" % (hid, ", ".join("%d: %.1f, %.0f" % (q["i"], q["h"], q["area"]) for q in g),
			", ".join("%d%s" % (q["i"], "*" if len(q["on"]) > 1 else "") for q in pods), cx, cz, "/".join(sorted(fl)), note))
	print("\n".join(rows))
	print("\n`*` = a podium shared with another house. Podiums under 40 m2 (stair heads, kiosks) are left out of this list.")
	loose = [q for q in low if not q.get("on")]
	print("\nLow parts touching no tall part (pavilions, sheds, kiosks): " + ", ".join("%d (h %.1f, %.0f m2, at %.0f %.0f, %s)" % (q["i"], q["h"], q["area"], q["c"][0], q["c"][1], flag(q)) for q in loose))
	for a in args:
		if a.startswith("--json="):
			Path(a[7:]).write_text(json.dumps(listing, indent=1) + "\n")
		if a.startswith("--svg="):
			write_svg(Path(a[6:]), parts, hs)


def write_svg(path, parts, hs):
	pal = ["#6aa3d8", "#e0a458", "#7fbf7b", "#c28ad6", "#d8d36a", "#5cc2c2", "#d88a8a", "#9aa5b8"]
	sc = 3.0
	x0, z0 = BOX[0], BOX[1]
	w, h = (BOX[2] - BOX[0]) * sc, (BOX[3] - BOX[1]) * sc
	est = zone("D19_ESTATE")
	s = ['<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d" viewBox="0 0 %d %d"><rect width="100%%" height="100%%" fill="#fff"/>' % (w, h, w, h)]
	s.append('<polygon points="%s" fill="none" stroke="#000" stroke-width="2" stroke-dasharray="8 5"/>' % " ".join("%.1f,%.1f" % ((x - x0) * sc, (z - z0) * sc) for x, z in est))

	def poly(q, col, op):
		pts = " ".join("%.1f,%.1f" % ((x - x0) * sc, (z - z0) * sc) for x, z in q["pts"])
		return '<polygon points="%s" fill="%s" fill-opacity="%.2f" stroke="%s" stroke-width="%s"/>' % (pts, col, op, "#333" if q["d19"] else "#d00000", "0.8" if q["d19"] else "2.5")
	for q in parts:
		if q["h"] < TALL:
			s.append(poly(q, "#bbbbbb", 0.5))
	for n, g in enumerate(hs):
		for q in g:
			s.append(poly(q, pal[n % len(pal)], 0.35 + min(q["h"], 34) / 70))
		cx = sum(q["c"][0] for q in g) / len(g)
		cz = sum(q["c"][1] for q in g) / len(g)
		s.append('<text x="%.0f" y="%.0f" font-size="15" font-family="sans-serif" font-weight="bold" text-anchor="middle">H%02d</text>' % ((cx - x0) * sc, (cz - z0) * sc, n + 1))
	for q in parts:
		s.append('<text x="%.0f" y="%.0f" font-size="8" font-family="sans-serif" fill="%s" text-anchor="middle">%d</text>' % ((q["c"][0] - x0) * sc, (q["c"][1] - z0) * sc + 11, "#555" if q["d19"] else "#d00000", q["i"]))
	s.append("</svg>")
	path.write_text("\n".join(s))


if __name__ == "__main__":
	main()
