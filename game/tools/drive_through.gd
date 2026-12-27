extends RefCounted
## The other half of rule R2 (check_colliders.gd, kind T): what is drawn at bumper height stops the car.
## check_colliders holds every collider against the drawing; this holds the drawing against the
## colliders. It drives instead of comparing outlines, so a wall inside a closed block, or a facade a
## hand's breadth in front of its collider, is no finding: from the sector's roads a car-wide disc
## spreads over every place the car's own height rule (map_builder.gd drive_height) and the colliders
## let it reach, and where the middle of the car can stand inside a drawn thing, the player drives
## through it. Used by check_colliders.gd on the sector and the bodies it has already built.

## The grid the car spreads over (m), and how far past the sector's edge it may go round.
const CELL := 1.0
const MARGIN := 24.0
## Half the car's width (m): no collider nearer than this to the middle of a place it can be.
const HALF_CAR := 0.9
## Bumper height over the surface the car stands on (m): from over a kerb or a low step to the bonnet.
const LOW := 0.4
const HIGH := 1.2
## A drawing this near the middle of the car is in it (m).
const INSIDE := 0.5
## Shorter than this (m, the longer side of a group of touching cells) is small furniture: poles,
## trunks, benches, bins, bollards are ghosts by decision (docs/design/drivable-city.md 3, answer G).
const LONG := 3.0
## Two surfaces at one place nearer than this in height are one level (m).
const LEVEL := 1.5

var map: Node3D
var space: PhysicsDirectSpaceState3D
var solid_mask := 0
var drawn_mask := 0
## What gives way when hit (a soft fence, hedge or low wall): the car goes on, and it is no finding.
var soft_mask := 0
## Stair flights, [from, to (Vector2), half width]: the car rides up steps by decision (answer R).
var rides: Array = []
## The outlines of the map's sunken stairs and seat rows (Array[PackedVector2Array]): the same decision.
var ride_rings: Array[PackedVector2Array] = []
## Places reached, for the check's summary.
var reached := 0
## Road points of the last search inside the map: with some, a car that reached nothing is a fault.
var starts := 0

var _rect: Rect2
var _nx := 0
var _away := {}  # cell -> how far the car has come from the nearest street (m, along the grid)
var _seen := {}  # cell -> PackedFloat32Array, the heights already driven or refused there
var _q := PhysicsShapeQueryParameters3D.new()
var _cyl := CylinderShape3D.new()


## The groups of places in sector `key` where the car drives inside a drawn thing, one Dictionary each:
## at (Vector2, a place in it), box (Rect2), length (m), y (the car's height), cells (m2), tall (cells
## with the drawing over the bonnet too), away (m driven from the nearest street). `roads`: the sector
## file's roads.
func find(key: Vector2i, roads: Array) -> Array:
	var side: float = map.SECTOR
	var own := Rect2(Vector2(key) * side, Vector2(side, side))
	_rect = own.grow(MARGIN)
	_nx = ceili(_rect.size.x / CELL)
	_seen.clear()
	reached = 0
	starts = 0
	_q.shape = _cyl
	_q.collide_with_areas = false
	var cells: Array[Vector2i] = []
	var heights := PackedFloat32Array()
	_away.clear()
	# The streets only: a service way is mapped into yards, garages and right through some buildings,
	# so the car has to find its own way onto it. Where no street lets it in (the map's edge), it
	# starts from the service ways.
	_start(roads.filter(func(r: Dictionary) -> bool: return str(r.get("k", "")) != "service"), cells, heights)
	if cells.is_empty():
		_start(roads, cells, heights)
	var hits := {}  # cell -> height
	var next := 0
	while next < cells.size():
		var c := cells[next]
		var h := heights[next]
		next += 1
		var at := _at(c)
		if own.has_point(at) and _touches(at, h, INSIDE, drawn_mask) and not _touches(at, h, HALF_CAR, soft_mask) and not _rides(at):
			hits[c] = h
		var away: float = _away.get(c, 0.0)
		for d: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var before := cells.size()
			_enter(c + d, h, cells, heights)
			if cells.size() > before and not _away.has(c + d):
				_away[c + d] = away + CELL
	reached = cells.size()
	return _groups(hits)


## Puts the car on `roads` every 4 m.
func _start(roads: Array, cells: Array[Vector2i], heights: PackedFloat32Array) -> void:
	for r: Dictionary in roads:
		var p: Array = r["p"]
		for i in range(0, p.size() - 3, 2):
			var a := Vector2(p[i], p[i + 1])
			var b := Vector2(p[i + 2], p[i + 3])
			var n := maxi(1, ceili(a.distance_to(b) / 4.0))
			for k in n:
				var c := _cell(a.lerp(b, float(k) / n))
				var at := _at(c)
				if _rect.has_point(at) and map.in_map(at):
					starts += 1
				_enter(c, map.terrain_height(at.x, at.y), cells, heights)
				if r.get("bridge", false):
					_enter(c, map.ground_height(at.x, at.y), cells, heights)


## The car tries to roll into cell `c` from height `near`; what it can drive is queued.
func _enter(c: Vector2i, near: float, cells: Array[Vector2i], heights: PackedFloat32Array) -> void:
	var at := _at(c)
	if not _rect.has_point(at):
		return
	var known: PackedFloat32Array = _seen.get(c, PackedFloat32Array())
	for h in known:
		if absf(h - near) < LEVEL:
			return
	var h: float = map.drive_height(at.x, at.y, near)
	for k in known:
		if absf(k - h) < LEVEL:
			return
	known.append(h)
	_seen[c] = known
	if not map.in_map(at) or map.in_water(at.x, at.y, h) or _touches(at, h, HALF_CAR, solid_mask):
		return
	cells.append(c)
	heights.append(h)


func _touches(at: Vector2, h: float, radius: float, mask: int, lo := LOW, hi := HIGH) -> bool:
	_cyl.radius = radius
	_cyl.height = hi - lo
	_q.collision_mask = mask
	_q.transform = Transform3D(Basis(), Vector3(at.x, h + (lo + hi) * 0.5, at.y))
	return not space.intersect_shape(_q, 1).is_empty()


## Whether a place lies on a stair flight (with its balustrade).
func _rides(at: Vector2) -> bool:
	for r: Array in rides:
		if Geometry2D.get_closest_point_to_segment(at, r[0], r[1]).distance_to(at) < float(r[2]) + HALF_CAR:
			return true
	for ring in ride_rings:
		if Geometry2D.is_point_in_polygon(at, ring):
			return true
		for i in ring.size():
			if Geometry2D.get_closest_point_to_segment(at, ring[i], ring[(i + 1) % ring.size()]).distance_to(at) < HALF_CAR:
				return true
	return false


## Touching cells joined; the groups at least LONG m long.
func _groups(hits: Dictionary) -> Array:
	var out: Array = []
	var left := hits.duplicate()
	while not left.is_empty():
		var first: Vector2i = left.keys()[0]
		left.erase(first)
		var group: Array[Vector2i] = [first]
		var box := Rect2i(first, Vector2i.ONE)
		var i := 0
		while i < group.size():
			for dx in range(-1, 2):
				for dz in range(-1, 2):
					var c := group[i] + Vector2i(dx, dz)
					if left.has(c):
						left.erase(c)
						group.append(c)
						box = box.merge(Rect2i(c, Vector2i.ONE))
			i += 1
		var length := Vector2(box.size).length() * CELL if mini(box.size.x, box.size.y) > 1 else maxi(box.size.x, box.size.y) * CELL
		if length < LONG:
			continue
		# The group's own cell nearest its middle, so the place named is in the drawing.
		var mid := Vector2(box.get_center())
		var best := first
		for c in group:
			if Vector2(c).distance_squared_to(mid) < Vector2(best).distance_squared_to(mid):
				best = c
		var tall := 0
		var away := INF
		for c in group:
			away = minf(away, _away.get(c, 0.0))
			if _touches(_at(c), hits[c], INSIDE, drawn_mask, HIGH, HIGH + 1.0):
				tall += 1
		out.append({"at": _at(best), "length": length, "y": float(hits[best]), "cells": group.size(), "tall": tall, "away": away,
				"box": Rect2(_rect.position + Vector2(box.position) * CELL, Vector2(box.size) * CELL)})
	return out


func _cell(p: Vector2) -> Vector2i:
	return Vector2i(((p - _rect.position) / CELL).floor())


func _at(c: Vector2i) -> Vector2:
	return _rect.position + (Vector2(c) + Vector2(0.5, 0.5)) * CELL
