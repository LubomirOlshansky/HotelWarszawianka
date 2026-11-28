#!/usr/bin/env python3 -I
"""The map side of a spec's volumes table: every mapped building part in a site's zone.

Usage:
  python3 -I tools/massing_parts.py X0,Z0,X1,Z1 [--min-h=0]    # a box in game metres
  python3 -I tools/massing_parts.py --at=X,Z [--radius=80]     # a square round a point
  ... --heights[=FILE.png]    # also the LoD2 roof levels inside every part, and a height picture

Prints one markdown row per mapped part of game/map/centrum.json whose centre is in the box:
its centre, height, corner count, the two sides of its bounding box along its longest edge, its
area, and whether the 2018 LoD2 model covers it (a part with no LoD2 has only the OpenStreetMap
height tag: count its storeys on the 3D view). The `3D view` and `verdict` cells are left open:
fill them from the 3D top view and the orbit views (tools/tiles3d/render.mjs), one row per
volume the view shows, adding rows for volumes the map does not have. tools/check_spec.py
rule S5 fails a spec whose Massing section has no such table.

`--heights` reads the LoD2 roofs (game/map/lod2.bin, GUGiK open data) on a 1 m grid and prints,
under each part, its roof levels: height above the part's lowest ground, area and centre of
every 3 m band holding 6 % of the part or more. One outline with a 21 m level and a 47 m level
is a block with a tower on it, not a 47 m slab (Apartamenty Murano, 2026-11-28): build each
level as its own volume. FILE.png (our own data: it may be shown) paints the heights, dark low
to bright high, with the part outlines in red.

Why (F, 2026-11-28): Gdański Business Center took every part in its box as its own. The
neighbour's stone house got the glass dress, and the tower stayed one outline though the view
shows two volumes of different heights. A mapped outline is not a volume until the view says so.
Standard library only.
"""
import array
import json
import math
import struct
import sys
import zlib
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def area(pts):
	return abs(sum(pts[i][0] * pts[(i + 1) % len(pts)][1] - pts[(i + 1) % len(pts)][0] * pts[i][1]
		for i in range(len(pts)))) / 2.0


def sides(pts):
	"""The part's extent along its longest edge and across it, metres."""
	best, axis = 0.0, (1.0, 0.0)
	for i in range(len(pts)):
		dx = pts[(i + 1) % len(pts)][0] - pts[i][0]
		dz = pts[(i + 1) % len(pts)][1] - pts[i][1]
		length = math.hypot(dx, dz)
		if length > best:
			best, axis = length, (dx / length, dz / length)
	along = [p[0] * axis[0] + p[1] * axis[1] for p in pts]
	across = [-p[0] * axis[1] + p[1] * axis[0] for p in pts]
	return max(along) - min(along), max(across) - min(across)


def roof_grid(x0, z0, x1, z1):
	"""{(i, j): top y} of the LoD2 mesh on a 1 m grid over the box, and {(i, j): lowest y}."""
	raw = (ROOT / "game" / "map" / "lod2.bin").read_bytes()
	count = int.from_bytes(raw[:4], "little")
	fl = array.array("f")
	fl.frombytes(raw[4:4 + count * 3 * 4])
	if sys.byteorder != "little":
		fl.byteswap()
	top, low = {}, {}
	for t in range(0, count, 3):
		v = [(fl[(t + k) * 3], fl[(t + k) * 3 + 1], fl[(t + k) * 3 + 2]) for k in range(3)]
		xs = [q[0] for q in v]
		zs = [q[2] for q in v]
		if max(xs) < x0 or min(xs) > x1 or max(zs) < z0 or min(zs) > z1:
			continue
		for q in v:
			key = (int(math.floor(q[0])), int(math.floor(q[2])))
			low[key] = min(low.get(key, 1e9), q[1])
		det = (v[1][2] - v[2][2]) * (v[0][0] - v[2][0]) + (v[2][0] - v[1][0]) * (v[0][2] - v[2][2])
		if abs(det) < 1e-6:
			continue
		for i in range(int(math.floor(min(xs))), int(math.floor(max(xs))) + 1):
			for j in range(int(math.floor(min(zs))), int(math.floor(max(zs))) + 1):
				px, pz = i + 0.5, j + 0.5
				a = ((v[1][2] - v[2][2]) * (px - v[2][0]) + (v[2][0] - v[1][0]) * (pz - v[2][2])) / det
				b = ((v[2][2] - v[0][2]) * (px - v[2][0]) + (v[0][0] - v[2][0]) * (pz - v[2][2])) / det
				c = 1.0 - a - b
				if a < -0.01 or b < -0.01 or c < -0.01:
					continue
				y = a * v[0][1] + b * v[1][1] + c * v[2][1]
				if y > top.get((i, j), -1e9):
					top[(i, j)] = y
	return top, low


def inside(pts, x, z):
	hit = False
	for i in range(len(pts)):
		ax, az = pts[i]
		bx, bz = pts[(i + 1) % len(pts)]
		if (az > z) != (bz > z) and x < ax + (bx - ax) * (z - az) / (bz - az):
			hit = not hit
	return hit


def levels(pts, top, low):
	"""The part's roof levels: [(height above its lowest ground, area m2, centre x, centre z)]."""
	xs = [q[0] for q in pts]
	zs = [q[1] for q in pts]
	cells = [(i, j) for i in range(int(min(xs)), int(max(xs)) + 1) for j in range(int(min(zs)), int(max(zs)) + 1)
		if (i, j) in top and inside(pts, i + 0.5, j + 0.5)]
	if not cells:
		return []
	ground = min((low[c] for c in cells if c in low), default=min(top[c] for c in cells))
	bands = {}
	for c in cells:
		bands.setdefault(int((top[c] - ground) // 3), []).append(c)
	out = []
	for band, group in sorted(bands.items()):
		if len(group) >= 0.06 * len(cells):
			mean = sum(top[c] - ground for c in group) / len(group)
			out.append((mean, len(group), sum(c[0] for c in group) / len(group) + 0.5, sum(c[1] for c in group) / len(group) + 0.5))
	return out


def write_png(path, x0, z0, x1, z1, top, outlines):
	"""A grey height picture, 3 px a metre, north up, outlines in red."""
	scale = 3
	w, h = int(x1 - x0) * scale, int(z1 - z0) * scale
	ys = [y for (i, j), y in top.items() if x0 <= i < x1 and z0 <= j < z1]
	lo, hi = (min(ys), max(ys)) if ys else (0.0, 1.0)
	img = bytearray(b"\x14\x18\x20" * (w * h))
	for (i, j), y in top.items():
		if not (x0 <= i < x1 and z0 <= j < z1):
			continue
		g = int(60 + 195 * (y - lo) / max(hi - lo, 1.0))
		for dy in range(scale):
			row = (int(j - z0) * scale + dy) * w
			for dx in range(scale):
				k = (row + int(i - x0) * scale + dx) * 3
				img[k:k + 3] = bytes((g, g, g))
	for pts in outlines:
		for n in range(len(pts)):
			ax, az = pts[n]
			bx, bz = pts[(n + 1) % len(pts)]
			steps = int(math.hypot(bx - ax, bz - az) * scale) + 1
			for s in range(steps + 1):
				px = int((ax + (bx - ax) * s / steps - x0) * scale)
				pz = int((az + (bz - az) * s / steps - z0) * scale)
				if 0 <= px < w and 0 <= pz < h:
					k = (pz * w + px) * 3
					img[k:k + 3] = b"\xe0\x30\x30"
	rows = b"".join(b"\x00" + bytes(img[r * w * 3:(r + 1) * w * 3]) for r in range(h))

	def chunk(kind, body):
		return struct.pack(">I", len(body)) + kind + body + struct.pack(">I", zlib.crc32(kind + body) & 0xffffffff)
	Path(path).write_bytes(b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 2, 0, 0, 0))
		+ chunk(b"IDAT", zlib.compress(rows, 6)) + chunk(b"IEND", b""))


def main(argv):
	opts = {a.split("=", 1)[0]: a.split("=", 1)[1] for a in argv if a.startswith("--") and "=" in a}
	pos = [a for a in argv if not a.startswith("--")]
	if "--at" in opts:
		x, z = (float(v) for v in opts["--at"].split(","))
		r = float(opts.get("--radius", 80))
		x0, z0, x1, z1 = x - r, z - r, x + r, z + r
	elif pos:
		x0, z0, x1, z1 = (float(v) for v in pos[0].split(","))
		x0, x1 = min(x0, x1), max(x0, x1)
		z0, z1 = min(z0, z1), max(z0, z1)
	else:
		print(__doc__)
		return 1
	min_h = float(opts.get("--min-h", 0))
	data = json.loads((ROOT / "game" / "map" / "centrum.json").read_text(encoding="utf-8"))
	lod2 = []
	lod2_file = ROOT / "game" / "map" / "lod2.json"
	if lod2_file.is_file():
		for f in json.loads(lod2_file.read_text(encoding="utf-8")).get("footprints", []):
			lod2.append((sum(f[0::2]) / (len(f) / 2), sum(f[1::2]) / (len(f) / 2)))
	want_heights = any(a == "--heights" or a.startswith("--heights=") for a in argv)
	top, low = roof_grid(x0, z0, x1, z1) if want_heights and (ROOT / "game" / "map" / "lod2.bin").is_file() else ({}, {})
	outlines = []
	rows = []
	for b in data["buildings"]:
		p = b["p"]
		pts = [(p[k], p[k + 1]) for k in range(0, len(p), 2)]
		if len(pts) < 3:
			continue
		cx = sum(q[0] for q in pts) / len(pts)
		cz = sum(q[1] for q in pts) / len(pts)
		if not (x0 <= cx <= x1 and z0 <= cz <= z1) or float(b.get("h", 0)) < min_h:
			continue
		a, c = sides(pts)
		near = any(math.hypot(cx - lx, cz - lz) < 12.0 for lx, lz in lod2)
		outlines.append(pts)
		text = (f"| {b.get('name') or 'part'} at {cx:.0f}, {cz:.0f} | h {float(b.get('h', 0)):.1f} m "
			f"({'LoD2' if near else 'OSM tag only'}), {len(pts)} corners, {a:.0f} x {c:.0f} m, {area(pts):.0f} m2 | ? | ? |")
		for lv in levels(pts, top, low) if top else []:
			text += f"\n    roof level {lv[0]:.0f} m: {lv[1]} m2 round {lv[2]:.0f}, {lv[3]:.0f}"
		rows.append((-float(b.get("h", 0)), text))
	print("| volume | map | 3D view | verdict |")
	print("| --- | --- | --- | --- |")
	for _, row in sorted(rows):
		print(row)
	png = opts.get("--heights", "")
	if png and top:
		write_png(png, x0, z0, x1, z1, top, outlines)
	print(f"massing_parts: {len(rows)} mapped parts in ({x0:.0f}, {z0:.0f}) to ({x1:.0f}, {z1:.0f})", file=sys.stderr)
	return 0


if __name__ == "__main__":
	sys.exit(main(sys.argv[1:]))
