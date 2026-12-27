extends RefCounted
## The cross-city line's cutting from the tunnel mouth west of Centralna past Warszawa Ochota to
## where the tracks climb out by Warszawa Główna (F, 2026-11-06: "rework the rails from Centralny
## to Ochota, it looks too bad"). The 10 m GUGiK grid blurs a 6 m deep cutting into soft slopes
## 15-20 m wide: the outer tracks climbed them (one 6 m up the south side), the ballast sheets ran
## up the banks and the floor rippled between the grid's points.
##
## This holds the cutting the tracks themselves describe: each track (OSM rails in BOX, not on a
## deck) sampled every STEP m; its floor is the lowest grid near it, smoothed along the track and
## evened out across neighbouring tracks; a sample is in the cutting when the ground beside it
## stands DEEP over that floor. The ground then lies flat at the floor within FLOOR_W of every
## track in the cutting, rises in a straight bank (BANK_MIN..BANK_MAX wide, from the grid's own
## rim) on each outer side, and blends back to the grid over SHOULDER. Between two tracks of the
## cutting the floor runs on (no bank between them). map_builder's terrain_height and drawn ground
## read `at`; it draws the walls, banks and fences from `edges`.
##
## Built from the whole map's rails (the index in streamed mode), so every sector agrees.

const BOX := Rect2(-3140.0, 740.0, 1250.0, 460.0)
## The WKD line's cutting beside Aleje Jerozolimskie, Warszawa Śródmieście WKD (F, 2026-12-03:
## "near the Varso with railroads is so bad"): OSM maps it `cutting=yes, layer=-1` from the
## terminus west of Rondo Czterdziestolatka to the tunnel under Plac Starynkiewicza, but it lay
## outside BOX, so its tracks ran at the street's height between the carriageways. The slot is
## only 7.5 m wide (OSM's fences), narrower than the 10 m grid can hold: the grid shows a soft
## 1-7 m dip, so the floor is set (FLOORS) and the sides are walls (WALLED), not read from it.
const WKD_BOX := Rect2(-1790.0, 685.0, 190.0, 85.0)
## Every box the cutting is looked for in.
const BOXES: Array[Rect2] = [BOX, WKD_BOX]
## [box, floor height]: a cutting whose floor is known, not read from the grid (WKD: the street
## stands at 14.2-14.5 m, the slot 6.5 m deep, room for the trains and their wire under it).
const FLOORS: Array = [[WKD_BOX, 7.7]]
## [box, half width]: a slot narrower than FLOOR_W either side (WKD: OSM's fences 7.5 m apart, the
## tracks 4 m apart in it; its two service bridges span just the fences, so the floor ends
## under their ends).
const FLOOR_WS: Array = [[WKD_BOX, 1.5]]
const STEP := 4.0
const FLOOR_W := 3.6         ## flat floor this far either side of a track's centre line
const BANK_MIN := 3.0
const BANK_MAX := 12.0
const SHOULDER := 4.0
const DEEP := 1.8            ## a sample is in the cutting when a side's rim stands this far over its floor
const LAT_LOW := 9.0         ## the floor: the lowest grid this far either side of the track
const SCAN := 28.0           ## the rim: the highest grid this far out
const NEAR_TRACK := 26.0     ## another track of the cutting this near on a side: no bank there
const SAME_FLOOR := 1.5      ## ... when its floor is within this of ours
const CELL := 16.0
const WALL_BELOW := 5.5      ## a bank narrower than this ...
const WALL_DEEP := 2.5       ## ... and deeper than this is a vertical retaining wall instead
const WALL_FLAT := 1.6       ## behind a wall's face the floor runs on this far (under its top) ...
## The WKD slot's ground under the coping is the street's level from this far behind the wall's face (a
## car stopped by the parapet has its middle 1.2 m back; the tracks' beds reach 0.8 m past the floor's edge).
const WKD_COPING_FROM := 1.0
const WALL_W := 3.0          ## ... then the ground climbs to the rim by here, all under the wall's top
const SUB_WALL := 10         ## the drawn ground's sub-cells by a wall (1 m: the step stays behind its face)
## Walled whatever the bank's width: the approach to the cross-city tunnel's west mouth.
## And the WKD's slot by Varso all along (WKD_BOX: concrete walls with a parapet, OSM's fences).
const WALLED: Array[Vector2] = [Vector2(-1953.5, 806.0), Vector2(-1695.0, 728.0)]
const WALLED_R := 150.0
const SUB := 5               ## the drawn ground's sub-cells a 10 m cell (2 m) over the cutting
## Build 20 M2 (Ochota, F: a white jagged "landslide" between Aleje Jerozolimskie and the platforms):
## the grid's blurred bank ran 8-11 m wide, under the pavement, where OSM maps the real retaining wall
## and its parapet (`setup`'s walls) 1-8 m from the tracks. A mapped wall across a bank ends it: the
## bank (grass) climbs from the floor to the wall's foot, the wall stands from there to the rim, and
## the pavement stays on top. Set back under SETBACK_MIN / 2 the face stands at the floor's edge (`_setback`).
const SETBACK_MIN := 2.0
const SETBACK_RUN := 1.6     ## the grass below a set-back wall: 1 m up per SETBACK_RUN m out (~32 degrees)
const SETBACK_WALL := 2.0    ## ... and the wall over it at least this high
const WALL_ALIGN := 0.9      ## a mapped wall counts when it runs this parallel to the track (|cos|, ~25 degrees)
const WALL_CELL := 16.0
const HELD_KIND := 2.25
const WALL_REACH := 1.5     ## a mapped wall this far past the bank's top (its smoothed width) still ends it

## Per track: {"p": PackedVector2Array samples, "f": floors, "cut": PackedByteArray,
## "b": PackedVector2Array bank widths (x left, y right: >0 a bank, 0 open, -1 another track),
## "r": PackedVector2Array rims (left, right), "w": walled sides, "s": a wall's setback from the floor's
## edge (0: its face stands at the edge)}. Left is +normal (-d.y, d.x).
var tracks: Array[Dictionary] = []
## The cut's bounds: `box` all of it, `boxes` one per region (BOXES), so a test near the WKD slot
## doesn't hold the ~0.3 km2 between it and the cutting west of Żelazna (their merged box made
## every ground strip there exact, s_-4_1 +19 % bytes: check_sector_weight).
var box := Rect2()
var boxes: Array[Rect2] = []
var _cells := {}
var _grid: Callable
## Mapped retaining walls by WALL_CELL cell, [a, b] segments (only while `setup` runs).
var _walls := {}


## What `at` reads, for the prebuilt city to keep (map_builder.gd `_rail_state`): the tracks, the box
## and the cells. `_grid` is only read while `setup` runs.
func state() -> Dictionary:
	return {"tracks": tracks, "box": box, "boxes": boxes, "cells": _cells}


## The cutting as `state` gave it, with no grid sampled again.
func restore(s: Dictionary) -> void:
	tracks.assign(s.get("tracks", []))
	box = s.get("box", Rect2())
	boxes.assign(s.get("boxes", [box]))
	_cells = s.get("cells", {})


func setup(rails: Array, grid: Callable, walls: Array = []) -> void:
	_grid = grid
	_index_walls(walls)
	tracks.clear()
	_cells.clear()
	box = Rect2()
	for r: Dictionary in rails:
		if r.has("dk") and int(r["dk"]) >= 0:
			continue
		var flat: Array = r["p"]
		var poly := PackedVector2Array()
		var inside := false
		for i in range(0, flat.size() - 1, 2):
			var q := Vector2(flat[i], flat[i + 1])
			poly.append(q)
			inside = inside or in_boxes(q)
		if not inside or poly.size() < 2:
			continue
		var pts := _resample(poly)
		if pts.size() < 2:
			continue
		tracks.append({"p": pts, "fw": _floor_w(pts)})
	if tracks.is_empty():
		return
	for t in tracks:
		_floor(t)
	# Even the floor out across the tracks: each sample takes the lowest floor of the other
	# tracks' samples beside it (twice, so a group of four agrees).
	for pass_ in 2:
		_index(false)
		for t in tracks:
			var pts: PackedVector2Array = t["p"]
			var f: PackedFloat32Array = t["f"]
			for k in pts.size():
				var o := _nearest_other(t, pts[k], 12.0, false)
				if o.x < INF and o.y < f[k] and f[k] - o.y < 2.5:
					f[k] = o.y
			t["f"] = f
	for t in tracks:
		_mark(t)
	_index(false)
	for t in tracks:
		_banks(t)
	_index(true)
	_walls.clear()


## The mapped retaining walls (OSM lines: map_builder.gd `_cut_walls`) near the cutting, by cell.
func _index_walls(walls: Array) -> void:
	_walls.clear()
	for poly: PackedVector2Array in walls:
		for i in poly.size() - 1:
			var a := poly[i]
			var b := poly[i + 1]
			if not _near_boxes(a, SCAN) and not _near_boxes(b, SCAN):
				continue
			for cz in range(floori(minf(a.y, b.y) / WALL_CELL), floori(maxf(a.y, b.y) / WALL_CELL) + 1):
				for cx in range(floori(minf(a.x, b.x) / WALL_CELL), floori(maxf(a.x, b.x) / WALL_CELL) + 1):
					var list: Array = _walls.get(Vector2i(cx, cz), [])
					list.append([a, b])
					_walls[Vector2i(cx, cz)] = list


## How far past the floor's edge (from p, out along nm) a mapped wall parallel to the track crosses,
## within `reach`; INF where none.
func _wall_across(p: Vector2, nm: Vector2, fw: float, reach: float) -> float:
	if _walls.is_empty():
		return INF
	var a := p + nm * fw
	var b := p + nm * (fw + reach)
	var best := INF
	var seen := {}
	var o := 0.0
	while o <= reach + WALL_CELL:
		var q := a + nm * minf(o, reach)
		for seg: Array in _walls.get(Vector2i(floori(q.x / WALL_CELL), floori(q.y / WALL_CELL)), []):
			if seen.has(seg):
				continue
			seen[seg] = true
			var d: Vector2 = (seg[1] - seg[0]).normalized()
			if absf(d.dot(Vector2(nm.y, -nm.x))) < WALL_ALIGN:
				continue
			var hit: Variant = Geometry2D.segment_intersects_segment(a, b, seg[0], seg[1])
			if hit != null:
				best = minf(best, (hit as Vector2).distance_to(a))
		o += WALL_CELL * 0.5
	return best


## A set-back wall's foot: the grass below it climbs SETBACK_RUN out per metre up, and leaves the
## wall at least SETBACK_WALL high (`at`, map_builder.gd's walls).
static func wall_foot(floor_h: float, rim: float, s: float) -> float:
	if s <= 0.0:
		return floor_h
	return floor_h + clampf(s / SETBACK_RUN, 0.0, maxf(rim - floor_h - SETBACK_WALL, 0.0))


## Samples every STEP m along the polyline (its own vertices' corners rounded off).
func _resample(poly: PackedVector2Array) -> PackedVector2Array:
	var out := PackedVector2Array([poly[0]])
	var carry := 0.0
	for i in poly.size() - 1:
		var a := poly[i]
		var b := poly[i + 1]
		var l := a.distance_to(b)
		if l < 0.01:
			continue
		var s := STEP - carry
		while s < l:
			out.append(a.lerp(b, s / l))
			s += STEP
		carry = l - (s - STEP)
	if out[out.size() - 1].distance_to(poly[poly.size() - 1]) > 0.3:
		out.append(poly[poly.size() - 1])
	return out


## Whether p lies in one of BOXES (where a track may be in the cutting).
static func in_boxes(p: Vector2) -> bool:
	for b: Rect2 in BOXES:
		if b.has_point(p):
			return true
	return false


static func _near_boxes(p: Vector2, by: float) -> bool:
	for b: Rect2 in BOXES:
		if b.grow(by).has_point(p):
			return true
	return false


## The half width of a track's floor: FLOOR_WS's where most of its samples lie in that box.
static func _floor_w(pts: PackedVector2Array) -> float:
	for f: Array in FLOOR_WS:
		var n := 0
		for q in pts:
			n += int((f[0] as Rect2).has_point(q))
		if n * 2 > pts.size():
			return float(f[1])
	return FLOOR_W


## Whether FLOORS sets the floor at p (map_builder.gd: a deck's approach does not fill the slot).
static func has_known_floor(p: Vector2) -> bool:
	return not is_nan(_known_floor(p))


## The floor FLOORS sets at p, or NAN where the grid gives it.
static func _known_floor(p: Vector2) -> float:
	for f: Array in FLOORS:
		if (f[0] as Rect2).has_point(p):
			return float(f[1])
	return NAN


static func _normal(pts: PackedVector2Array, k: int) -> Vector2:
	var d := (pts[mini(k + 1, pts.size() - 1)] - pts[maxi(k - 1, 0)]).normalized()
	return Vector2(-d.y, d.x)


func _floor(t: Dictionary) -> void:
	var pts: PackedVector2Array = t["p"]
	var n := pts.size()
	var raw := PackedFloat32Array()
	raw.resize(n)
	for k in n:
		var known := _known_floor(pts[k])
		if not is_nan(known):
			raw[k] = known
			continue
		if not _near_boxes(pts[k], 40.0):
			raw[k] = _grid.call(pts[k].x, pts[k].y)
			continue
		var nm := _normal(pts, k)
		var lo := INF
		var o := -LAT_LOW
		while o <= LAT_LOW + 0.01:
			var q := pts[k] + nm * o
			lo = minf(lo, _grid.call(q.x, q.y))
			o += 1.5
		raw[k] = lo
	# The lowest over 20 m either way (a cutting's floor, not the grid's ripples), then smoothed.
	var low := PackedFloat32Array()
	low.resize(n)
	for k in n:
		var m := INF
		for j in range(maxi(0, k - 5), mini(n, k + 6)):
			m = minf(m, raw[j])
		low[k] = m
	t["f"] = _blur(_blur(low, 4), 4)


static func _blur(v: PackedFloat32Array, r: int) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	out.resize(v.size())
	for k in v.size():
		var s := 0.0
		var c := 0
		for j in range(maxi(0, k - r), mini(v.size(), k + r + 1)):
			s += v[j]
			c += 1
		out[k] = s / c
	return out


## In the cutting: inside BOX and a side's rim DEEP over the floor; closed over gaps of 2 samples.
func _mark(t: Dictionary) -> void:
	var pts: PackedVector2Array = t["p"]
	var f: PackedFloat32Array = t["f"]
	var n := pts.size()
	var raw := PackedByteArray()
	raw.resize(n)
	for k in n:
		if not in_boxes(pts[k]):
			continue
		var nm := _normal(pts, k)
		var top := -INF
		for sgn in [1.0, -1.0]:
			var o := FLOOR_W
			while o <= SCAN:
				var q: Vector2 = pts[k] + nm * sgn * o
				top = maxf(top, _grid.call(q.x, q.y))
				o += 2.0
		raw[k] = 1 if top - f[k] > DEEP else 0
	var cut := raw.duplicate()
	for k in n:
		if raw[k] == 1:
			continue
		var before := false
		var after := false
		for j in range(maxi(0, k - 2), k):
			before = before or raw[j] == 1
		for j in range(k + 1, mini(n, k + 3)):
			after = after or raw[j] == 1
		if before and after:
			cut[k] = 1
	t["cut"] = cut


## Each side's bank: none where another track of the cutting lies within NEAR_TRACK on that
## side at about our floor (the floor runs on to it); else from the floor's edge up to where
## the grid reaches its rim, BANK_MIN..BANK_MAX wide, and short of any track up there.
func _banks(t: Dictionary) -> void:
	var fw := float(t.get("fw", FLOOR_W))
	var pts: PackedVector2Array = t["p"]
	var f: PackedFloat32Array = t["f"]
	var cut: PackedByteArray = t["cut"]
	var n := pts.size()
	var bl := PackedFloat32Array()
	var br := PackedFloat32Array()
	var rl := PackedFloat32Array()
	var rr := PackedFloat32Array()
	# How far the other track an inner side runs on to lies (INF where none): the floor runs on
	# only that far (at a junction the scan meets the branch a few metres off, and the floor ran
	# on 23 m into the street by the WKD slot: check_rail_cut step 7).
	var ol := PackedFloat32Array()
	var orr := PackedFloat32Array()
	var sl := PackedFloat32Array()  # a mapped wall's setback a side (-1: none)
	var sr := PackedFloat32Array()
	for arr in [bl, br, rl, rr, ol, orr, sl, sr]:
		arr.resize(n)
	sl.fill(-1.0)
	sr.fill(-1.0)
	ol.fill(INF)
	orr.fill(INF)
	for k in n:
		if cut[k] == 0 and (k == 0 or cut[k - 1] == 0) and (k == n - 1 or cut[k + 1] == 0):
			continue  # no bank needed (its neighbours' smoothing reads zeros)
		var nm := _normal(pts, k)
		for side in 2:
			var sgn := 1.0 if side == 0 else -1.0
			var rim := -INF
			var o := fw
			while o <= SCAN:
				var q: Vector2 = pts[k] + nm * sgn * o
				rim = maxf(rim, _grid.call(q.x, q.y))
				o += 2.0
			var b := 0.0
			var inner := false
			var other := INF
			# From 3.5 m: a track that runs on top of this one (the two sides of a switch, 0-1.5 m
			# apart) is not beside it; seen from 2 m it made the WKD slot's south side by the
			# crossover "inner", unwalled and its floor open to the street (check_rail_cut step 7).
			o = 3.5
			while o <= NEAR_TRACK:
				var q: Vector2 = pts[k] + nm * sgn * o
				var hit := _track_at(t, q, 1.6)
				if hit.x < INF:
					if absf(hit.y - f[k]) < SAME_FLOOR:
						inner = true
					other = minf(other, o)
					break
				o += 1.0
			if inner:
				b = -1.0
				if side == 0:
					ol[k] = other
				else:
					orr[k] = other
			elif rim - f[k] > 1.0:
				o = fw
				while o <= SCAN:
					var q: Vector2 = pts[k] + nm * sgn * o
					if _grid.call(q.x, q.y) >= rim - 0.6:
						break
					o += 1.0
				b = clampf(o - fw, BANK_MIN, BANK_MAX)
				if other < INF:
					b = clampf(other - 3.0 - fw, 0.5, b)
				var dw := _wall_across(pts[k], nm * sgn, fw, b + WALL_REACH)
				if dw < INF:
					if side == 0:
						sl[k] = dw
					else:
						sr[k] = dw
			if side == 0:
				bl[k] = b
				rl[k] = rim
			else:
				br[k] = b
				rr[k] = rim
	# Smooth the banks' widths and rims along the track (an inner side stays inner).
	var sbl := _blur(_clean(bl), 3)
	var sbr := _blur(_clean(br), 3)
	var srl := _blur(rl, 3)
	var srr := _blur(rr, 3)
	var b2 := PackedVector2Array()
	var r2 := PackedVector2Array()
	var o2 := PackedVector2Array()
	var walls := PackedVector2Array()
	var sets := PackedVector2Array()
	var ssl := _masked_blur(_close_gaps(sl, 3), 2)
	var ssr := _masked_blur(_close_gaps(sr, 3), 2)
	for k in n:
		var b := Vector2(-1.0 if bl[k] < 0.0 else sbl[k], -1.0 if br[k] < 0.0 else sbr[k])
		var r := Vector2(srl[k], srr[k])
		# Too narrow for a bank this deep: a concrete retaining wall (by the tunnel's mouth).
		var wall := Vector2.ZERO
		var below := WALL_BELOW
		for q: Vector2 in WALLED:
			if pts[k].distance_to(q) < WALLED_R:
				below = INF  # the tunnel's approach is walled all along (Mapillary, Feb 2026)
		if b.x > 0.25 and b.x < below and r.x - f[k] > WALL_DEEP:
			b.x = WALL_W
			wall.x = 1.0
		if b.y > 0.25 and b.y < below and r.y - f[k] > WALL_DEEP:
			b.y = WALL_W
			wall.y = 1.0
		# A mapped wall across the bank: the bank ends at it (SETBACK_MIN).
		var sb := Vector2.ZERO
		if ssl[k] >= 0.0 and b.x > 0.25 and r.x - f[k] > WALL_DEEP:
			sb.x = _setback(ssl[k])
			b.x = sb.x + WALL_W
			wall.x = 1.0
		if ssr[k] >= 0.0 and b.y > 0.25 and r.y - f[k] > WALL_DEEP:
			sb.y = _setback(ssr[k])
			b.y = sb.y + WALL_W
			wall.y = 1.0
		sets.append(sb)
		b2.append(b)
		r2.append(r)
		o2.append(Vector2(ol[k], orr[k]))
		walls.append(wall)
	t["b"] = b2
	t["r"] = r2
	t["o"] = o2
	t["w"] = walls
	t["s"] = sets
	t["cut"] = cut


## A mapped wall's setback as built: none under SETBACK_MIN / 2, the whole from SETBACK_MIN, ramped
## between (a step in the face where the wall nears the floor's edge staggered its coping).
static func _setback(d: float) -> float:
	var lo := SETBACK_MIN * 0.5
	if d <= lo:
		return 0.0
	return d if d >= SETBACK_MIN else (d - lo) * SETBACK_MIN / (SETBACK_MIN - lo)


## A mapped wall missed by up to `r` samples between two that found it (a ray through a joint of
## its segments, a short jog across the track: Ochota's wall meets its parapet so) is there too.
static func _close_gaps(v: PackedFloat32Array, r: int) -> PackedFloat32Array:
	var out := v.duplicate()
	for k in v.size():
		if v[k] >= 0.0:
			continue
		var a := -1
		var b := -1
		for j in range(k - 1, maxi(-1, k - r - 1), -1):
			if v[j] >= 0.0:
				a = j
				break
		for j in range(k + 1, mini(v.size(), k + r + 1)):
			if v[j] >= 0.0:
				b = j
				break
		if a >= 0 and b >= 0 and b - a <= r + 1:
			out[k] = lerpf(v[a], v[b], float(k - a) / float(b - a))
	return out


## Blur over the samples that have a value (>= 0), leaving the rest at -1 (a wall's setback).
static func _masked_blur(v: PackedFloat32Array, r: int) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	out.resize(v.size())
	for k in v.size():
		out[k] = -1.0
		if v[k] < 0.0:
			continue
		var s := 0.0
		var c := 0
		for j in range(maxi(0, k - r), mini(v.size(), k + r + 1)):
			if v[j] >= 0.0:
				s += v[j]
				c += 1
		out[k] = s / c
	return out


## Widths for smoothing: an inner side (-1) counts as no bank.
static func _clean(v: PackedFloat32Array) -> PackedFloat32Array:
	var out := v.duplicate()
	for k in out.size():
		out[k] = maxf(out[k], 0.0)
	return out


func _key(p: Vector2) -> Vector2i:
	return Vector2i(floori(p.x / CELL), floori(p.y / CELL))


## Every segment in the cells its reach covers: (track << 16) | segment. `cut_only`: only the
## cutting's segments, grown by their banks (for `at`); else all, grown by NEAR_TRACK.
func _index(cut_only: bool) -> void:
	_cells.clear()
	box = Rect2()
	boxes.clear()
	for i in BOXES.size():
		boxes.append(Rect2())
	for ti in tracks.size():
		var t: Dictionary = tracks[ti]
		var pts: PackedVector2Array = t["p"]
		var cut: PackedByteArray = t.get("cut", PackedByteArray())
		for k in pts.size() - 1:
			var reach := 2.0
			if cut_only:
				if cut[k] == 0 and cut[k + 1] == 0:
					continue
				var b: PackedVector2Array = t["b"]
				reach = float(t.get("fw", FLOOR_W)) + maxf(maxf(b[k].x, b[k].y), maxf(b[k + 1].x, b[k + 1].y)) + SHOULDER + 1.0
			var lo := pts[k].min(pts[k + 1]) - Vector2.ONE * reach
			var hi := pts[k].max(pts[k + 1]) + Vector2.ONE * reach
			var r := Rect2(lo, hi - lo)
			box = r if not box.has_area() else box.merge(r)
			var bi := _region((pts[k] + pts[k + 1]) * 0.5)
			boxes[bi] = r if not boxes[bi].has_area() else boxes[bi].merge(r)
			for cz in range(floori(lo.y / CELL), floori(hi.y / CELL) + 1):
				for cx in range(floori(lo.x / CELL), floori(hi.x / CELL) + 1):
					var key := Vector2i(cx, cz)
					var list: PackedInt32Array = _cells.get(key, PackedInt32Array())
					list.append((ti << 16) | k)
					_cells[key] = list


## Which of BOXES (by index) a point belongs to: the nearest box.
static func _region(p: Vector2) -> int:
	var best := 0
	var bd := INF
	for i in BOXES.size():
		var b: Rect2 = BOXES[i]
		var d := (p.clamp(b.position, b.end) - p).length()
		if d < bd:
			bd = d
			best = i
	return best


## Whether p lies in the cut's bounds (grown by `by`): one region's, not the box spanning them.
func has(p: Vector2, by := 0.0) -> bool:
	for b: Rect2 in boxes:
		if b.has_area() and b.grow(by).has_point(p):
			return true
	return false


## Whether a rectangle meets the cut's bounds (one region's).
func touches(r: Rect2) -> bool:
	for b: Rect2 in boxes:
		if b.has_area() and b.intersects(r):
			return true
	return false


## The nearest sample segment of another track to p within `reach`: (distance, its floor).
func _nearest_other(own: Dictionary, p: Vector2, reach: float, _unused: bool) -> Vector2:
	var best := Vector2(INF, INF)
	for code: int in _near_codes(p, reach):
		var t: Dictionary = tracks[code >> 16]
		if t == own:
			continue
		var pts: PackedVector2Array = t["p"]
		var k := code & 0xffff
		var a := pts[k]
		var ab := pts[k + 1] - a
		var u := clampf((p - a).dot(ab) / maxf(ab.length_squared(), 0.0001), 0.0, 1.0)
		var d := p.distance_to(a + ab * u)
		if d < best.x and d <= reach:
			var f: PackedFloat32Array = t["f"]
			best = Vector2(d, lerpf(f[k], f[k + 1], u))
	return best


## Another track within `reach` of p: (distance, its floor), or INF.
func _track_at(own: Dictionary, p: Vector2, reach: float) -> Vector2:
	return _nearest_other(own, p, reach, false)


## The segments indexed in the cells within `reach` of p (a segment may come twice).
func _near_codes(p: Vector2, reach: float) -> PackedInt32Array:
	var out := PackedInt32Array()
	var lo := _key(p - Vector2.ONE * reach)
	var hi := _key(p + Vector2.ONE * reach)
	for cz in range(lo.y, hi.y + 1):
		for cx in range(lo.x, hi.x + 1):
			out.append_array(_cells.get(Vector2i(cx, cz), PackedInt32Array()))
	return out


## The cutting at plan point p: Vector3(height, kind, lateral distance past the floor's edge);
## kind 0 outside, 1 the floor, 2 a bank, 3 the shoulder back to the grid (g: the grid there);
## HELD_KIND (a bank, 2-2.5) the grass below a set-back wall and the strip behind its face: the wall
## holds it, no approach raises it (map_builder.gd `_fill_height`).
func at(x: float, z: float, g: float) -> Vector3:
	var p := Vector2(x, z)
	if not box.has_point(p):
		return Vector3(g, 0.0, 0.0)
	var nr := _nearest(p)
	if nr.x < 0.0:
		return Vector3(g, 0.0, 0.0)
	var bt := int(nr.x)
	var bk := int(nr.y)
	var bu := nr.z
	var blat := nr.w
	var best := absf(blat)
	var t: Dictionary = tracks[bt]
	var cut: PackedByteArray = t["cut"]
	var f: PackedFloat32Array = t["f"]
	var floor_h := lerpf(f[bk], f[bk + 1], bu)
	# Cut weight: 1 where both ends are in, fading over the segment where one is.
	var w := lerpf(float(cut[bk]), float(cut[bk + 1]), bu)
	if w <= 0.0:
		return Vector3(g, 0.0, 0.0)
	var past := best - float(t.get("fw", FLOOR_W))
	var h := floor_h
	var kind := 1.0
	if past > 0.0:
		var bv: Vector2 = (t["b"] as PackedVector2Array)[bk].lerp((t["b"] as PackedVector2Array)[bk + 1], bu)
		var rv: Vector2 = (t["r"] as PackedVector2Array)[bk].lerp((t["r"] as PackedVector2Array)[bk + 1], bu)
		var left := blat > 0.0
		var b := bv.x if left else bv.y
		var rim := rv.x if left else rv.y
		var wv: Vector2 = (t["w"] as PackedVector2Array)[bk].lerp((t["w"] as PackedVector2Array)[bk + 1], bu)
		var walled := (wv.x if left else wv.y) > 0.5
		var sv := Vector2.ZERO
		if t.has("s"):
			sv = (t["s"] as PackedVector2Array)[bk].lerp((t["s"] as PackedVector2Array)[bk + 1], bu)
		var s := sv.x if left else sv.y
		if walled and past < b and s > 0.0 and past < s:
			h = lerpf(floor_h, wall_foot(floor_h, rim, s), past / s)  # the grass below a set-back wall
			kind = HELD_KIND
		elif walled and past < b:
			var foot := wall_foot(floor_h, rim, s)
			var q := past - s
			h = foot if q < WALL_FLAT else lerpf(foot, maxf(rim, foot), (q - WALL_FLAT) / maxf(b - s - WALL_FLAT, 0.01))
			kind = HELD_KIND if s > 0.0 and q < WALL_FLAT else 2.0
			if q >= WKD_COPING_FROM and not is_nan(_known_floor(p)):
				# The WKD slot by Varso (F, 2026-12-17: a car drove over the north wall by the car park
				# and fell 6.4 m): the coping slab over the wall is the street's ground, so a vehicle
				# is held by the parapet at the face instead of sinking into the hidden dip under it.
				h = maxf(rim, foot)
		elif b < 0.0 and past <= _other_gap(t, bk, bu, left):
			h = floor_h  # another track's floor beyond: the floor runs on, as far as that track
		elif b < 0.0:
			return Vector3(g, 0.0, 0.0)
		elif b < 0.25:
			# An open side: from the floor back to the grid over the shoulder.
			if past >= SHOULDER:
				return Vector3(g, 0.0, 0.0)
			h = lerpf(floor_h, g, past / SHOULDER)
			kind = 3.0
		elif past < b:
			h = lerpf(floor_h, maxf(rim, floor_h), past / b)
			kind = 2.0
		elif past < b + SHOULDER:
			h = lerpf(maxf(rim, g), g, (past - b) / SHOULDER)
			kind = 3.0
		else:
			return Vector3(g, 0.0, 0.0)
	if w < 1.0:
		h = lerpf(g, h, w)
	return Vector3(h, kind, past)


## The nearest track segment to p: Vector4(track, segment, u along it, signed lateral distance);
## x -1 where none (`at`, `wall_band`).
func _nearest(p: Vector2) -> Vector4:
	var codes: PackedInt32Array = _cells.get(_key(p), PackedInt32Array())
	var best := INF
	var out := Vector4(-1.0, 0.0, 0.0, 0.0)
	for code in codes:
		var t: Dictionary = tracks[code >> 16]
		var pts: PackedVector2Array = t["p"]
		var k := code & 0xffff
		var a := pts[k]
		var ab := pts[k + 1] - a
		var l2 := ab.length_squared()
		if l2 < 0.0001:
			continue
		var u := (p - a).dot(ab) / l2
		# Butt ends: nothing past a track's first or last sample (the tunnel's mouth).
		if (u < 0.0 and k == 0) or (u > 1.0 and k == pts.size() - 2):
			continue
		u = clampf(u, 0.0, 1.0)
		var lat := ab.cross(p - a) / sqrt(l2)
		if absf(lat) < best:
			best = absf(lat)
			out = Vector4(code >> 16, k, u, lat)
	return out


## Where p lies against a walled side's drawn wall: metres past the back of its top band (the face
## at the setback, then WALL_W + 0.4 of coping, map_builder.gd `_cut_wall_piece`), negative in front
## of it or under it; INF where p's side is not walled (check_rail_cut step 10).
func wall_band(x: float, z: float) -> float:
	var p := Vector2(x, z)
	if not box.has_point(p):
		return INF
	var nr := _nearest(p)
	if nr.x < 0.0:
		return INF
	var t: Dictionary = tracks[int(nr.x)]
	var k := int(nr.y)
	var left := nr.w > 0.0
	var wv: Vector2 = (t["w"] as PackedVector2Array)[k].lerp((t["w"] as PackedVector2Array)[k + 1], nr.z)
	if (wv.x if left else wv.y) <= 0.5:
		return INF
	var sv := Vector2.ZERO
	if t.has("s"):
		sv = (t["s"] as PackedVector2Array)[k].lerp((t["s"] as PackedVector2Array)[k + 1], nr.z)
	var past := absf(nr.w) - float(t.get("fw", FLOOR_W))
	return past - ((sv.x if left else sv.y) + WALL_W + 0.4)


## How far past the floor's edge an inner side's floor runs on: to the other track it found.
static func _other_gap(t: Dictionary, k: int, u: float, left: bool) -> float:
	if not t.has("o"):
		return INF
	var ov: PackedVector2Array = t["o"]
	var a := ov[k].x if left else ov[k].y
	var b := ov[k + 1].x if left else ov[k + 1].y
	if is_inf(a) or is_inf(b):
		return minf(a, b)
	return lerpf(a, b, u)


## The outer edges of the cutting, as polylines: [{"toe": PackedVector2Array (the floor's edge),
## "top": PackedVector2Array (the bank's top), "fh": PackedFloat32Array floors, "rh": rims}].
## One run per stretch of a track side that has a bank at least 1.2 m high. "s": a wall's setback from
## the toe per point (0: its face at the toe; else grass from the toe to it, `wall_foot`).
func edges() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for t in tracks:
		var fw := float(t.get("fw", FLOOR_W))
		var pts: PackedVector2Array = t["p"]
		var f: PackedFloat32Array = t["f"]
		var cut: PackedByteArray = t["cut"]
		var bs: PackedVector2Array = t["b"]
		var rs: PackedVector2Array = t["r"]
		var ws: PackedVector2Array = t["w"]
		var ss: PackedVector2Array = t.get("s", PackedVector2Array())
		for side in 2:
			var setb := PackedFloat32Array()
			var toe := PackedVector2Array()
			var top := PackedVector2Array()
			var fh := PackedFloat32Array()
			var rh := PackedFloat32Array()
			var outs := PackedVector2Array()
			var wall := PackedByteArray()
			for k in pts.size() + 1:
				var ok := false
				if k < pts.size():
					var b := bs[k].x if side == 0 else bs[k].y
					var rim := rs[k].x if side == 0 else rs[k].y
					var w := (ws[k].x if side == 0 else ws[k].y) > 0.5
					ok = cut[k] == 1 and (b >= BANK_MIN - 0.01 or w) and rim - f[k] > 1.2
					if ok:
						var nm := _normal(pts, k) * (1.0 if side == 0 else -1.0)
						toe.append(pts[k] + nm * fw)
						top.append(pts[k] + nm * (fw + b))
						fh.append(f[k])
						rh.append(maxf(rim, f[k]))
						outs.append(nm)
						wall.append(1 if w else 0)
						setb.append(0.0 if ss.is_empty() else (ss[k].x if side == 0 else ss[k].y))
				if not ok and toe.size() > 0:
					if toe.size() >= 3:
						out.append({"toe": toe, "top": top, "fh": fh, "rh": rh, "out": outs, "wall": wall, "s": setb})
					setb = PackedFloat32Array()
					toe = PackedVector2Array()
					top = PackedVector2Array()
					fh = PackedFloat32Array()
					rh = PackedFloat32Array()
					outs = PackedVector2Array()
					wall = PackedByteArray()
	return out


## The 10 m grid cells (i, j of a grid from x0, z0 with `step`) the cutting's ground reaches, and
## their sub-cells a side: SUB_WALL by a retaining wall, SUB elsewhere.
func cells(x0: float, z0: float, step: float) -> Dictionary:
	var seen := {}
	for t in tracks:
		var pts: PackedVector2Array = t["p"]
		var cut: PackedByteArray = t["cut"]
		var bs: PackedVector2Array = t["b"]
		var ws: PackedVector2Array = t["w"]
		for k in pts.size():
			if cut[k] == 0 and (k == 0 or cut[k - 1] == 0) and (k == pts.size() - 1 or cut[k + 1] == 0):
				continue
			var reach := float(t.get("fw", FLOOR_W)) + maxf(maxf(bs[k].x, bs[k].y), 0.0) + SHOULDER + 1.0
			var sub := SUB_WALL if ws[k].x > 0.5 or ws[k].y > 0.5 else SUB
			for cz in range(floori((pts[k].y - reach - z0) / step), floori((pts[k].y + reach - z0) / step) + 1):
				for cx in range(floori((pts[k].x - reach - x0) / step), floori((pts[k].x + reach - x0) / step) + 1):
					var c := Vector2i(cx, cz)
					seen[c] = maxi(int(seen.get(c, 0)), sub)
	return seen
