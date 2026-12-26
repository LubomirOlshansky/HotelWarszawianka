extends "res://scripts/landmarks/shared.gd"
## The houses of the west side of Plac Małachowskiego and Królewska that had no model of their own (squares F6 and E7,
## 2026-12-26). One quiet site per house, shapes from the 3D view and the laser heights, fronts from
## street photos (docs/landmarks/specs/<key>.md). Heights are metres over the house's lowest ground.


func _find_malachowskiego_houses() -> void:
	pass


## A house takes the mapped outlines its `anchors` stand in; `rings` are its own plans, for picking.
func _mk_find(key: String, make: StringName, anchors: Array, rings: Array, photo_fronts: Array = []) -> void:
	var zones: Array = []
	for at: Vector2 in anchors:
		var ring := _tallest_at(at)
		if ring.size() < 3:
			return
		zones.append(ring)
		# The map drops its own house by its vertex mean and the measured roof by the middle of its
		# box; either can fall outside a bent outline.
		var box := Rect2(ring[0], Vector2.ZERO)
		for p in ring:
			box = box.expand(p)
		for middle: Vector2 in [_centre(ring), box.get_center()]:
			if not Geometry2D.is_point_in_polygon(middle, ring):
				zones.append(_square(middle, 0.6))
	_add_site(key, zones)
	sites[-1]["box"] = sites[-1]["box"].grow(1.8)
	sites[-1]["make"] = make
	sites[-1]["quiet"] = true
	var picks: Array[PackedVector2Array] = []
	picks.assign(rings)
	sites[-1]["pick_rings"] = picks
	if not photo_fronts.is_empty():
		sites[-1]["replaces_photo_fronts"] = photo_fronts
