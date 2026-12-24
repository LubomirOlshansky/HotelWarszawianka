extends Node3D
## The base of every place script (pipeline review item 7, 2026-11-13): a spot in the city with
## its own dressing (furniture, signs, standing people, a small structure) that is not a
## landmark site. A place is one script that extends this and one row in `Places.TABLE`
## (places.gd); main.gd never wires one by hand.
##
## Static dressing in the actors' material (`Models.material()`) goes through `pour`: the place
## hands its surface tool over, and places.gd merges everything poured into one
## MeshInstance3D per map sector, so the dressing costs one draw call per sector however many
## places stand in it. Anything else (a mesh with its own material, something that moves, a
## StaticBody3D) goes through `part`.
##
## Without an owner (a check builds the place alone) `pour` makes the MeshInstance3D the scripts
## made by hand before this base existed, so a place can still be looked at on its own.

const _Models := preload("res://scripts/models.gd")

## The city (ground heights, the sunk rings), as main.gd always gave it.
var map: Node3D
## What main.gd hands every place (places.gd sets it before `build`): "data" (the map's data),
## "dialogue", "clock" (TimeOfDay.local_clock), "focus", "vehicle", "parked" (SoftThings.add_parked)
## and "logs" ({"tamka": bool}, the `--tamka-log` flag).
var ctx := {}
## Pieces placed, for the log line (a place that counts keeps it).
var count := 0
## The place's own triangle count, for scripts that print it (the owner counts from `pour` and
## `part` itself and does not read this).
var tris := 0
## Triangles poured to the owner (or to the fallback instance) and the draw items added by `part`
## with their triangles: what places.gd and check_places.gd read.
var poured := 0
var own_parts := 0
var part_tris := 0
## The owner (places.gd) taking the poured meshes; null when the place is built alone.
var hub: Node


## Builds the place. Virtual: every place script overrides it and takes everything it needs from
## `map` and `ctx`.
func build() -> void:
	pass


## The player's horn at `at` (Places.honk, from buses.gd `honk`). Virtual: a place that answers
## the horn overrides it.
func honk(_at: Vector3) -> void:
	pass


## Hands over a surface tool of static dressing, drawn in `Models.material()`. `label` names the
## stand-alone instance only. Dressing spanning a sector boundary may use a point in its bounds
## as the batch anchor so that it shares a neighbouring sector's existing batch.
## The tool's arrays go to the owner as they are, never through a mesh of their own: a mesh is
## uploaded to the graphics chip and reading it back for the merge stops the whole renderer
## (2026-12-21, docs/changes/2026-12-21-faster-places.md).
func pour(st: SurfaceTool, shadows := true, label := "", sector_anchor := Vector2.INF) -> void:
	_pour(st, shadows, label, sector_anchor, &"")


## Like `pour`, for dressing that only stands in Lato (a café garden's umbrellas, tables, chairs and
## the people at them): the hub merges it into its own per-sector mesh and hides that in Zima
## (places.gd `bind_season`). Built alone (a check) it is a plain instance in the group "summer_set".
func pour_summer(st: SurfaceTool, shadows := true, label := "", sector_anchor := Vector2.INF) -> void:
	_pour(st, shadows, label, sector_anchor, &"summer_set")


## The other way round: dressing that only stands in Zima (the air domes over the tennis courts).
func pour_winter(st: SurfaceTool, shadows := true, label := "", sector_anchor := Vector2.INF) -> void:
	_pour(st, shadows, label, sector_anchor, &"winter_set")


## Like `pour`, for dressing that belongs to the city's Christmas (the shoppers of a market): it stands
## and goes with the rest of the Christmas set (map_builder.gd XMAS_SET, `show_xmas`).
func pour_xmas(st: SurfaceTool, shadows := true, label := "", sector_anchor := Vector2.INF) -> void:
	_pour(st, shadows, label, sector_anchor, &"xmas_set")


func _pour(st: SurfaceTool, shadows: bool, label: String, sector_anchor: Vector2, set_group: StringName) -> void:
	if hub != null:
		var arrays := st.commit_to_arrays()
		var n := _Models.arrays_triangles(arrays)
		poured += n
		if n == 0:
			return
		var anchor := sector_anchor
		if anchor == Vector2.INF:
			var c := st.get_aabb().get_center()
			anchor = Vector2(c.x, c.z)
		# a hub without the sets (a check's collector) takes them as plain dressing
		if set_group != &"" and hub.has_method("take_set"):
			hub.call("take_set", arrays, shadows, anchor, set_group)
		else:
			hub.call("take", arrays, shadows, anchor)
		return
	var mi := MeshInstance3D.new()
	if label != "":
		mi.name = label
	mi.mesh = st.commit()
	poured += mesh_triangles(mi.mesh)
	mi.material_override = _Models.material()
	if not shadows:
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if set_group == &"xmas_set":
		join_xmas(mi)
	elif set_group != &"":
		mi.add_to_group(set_group)
	add_child(mi)


## Adds a node that is not poured dressing: a mesh with its own material, something that moves, a
## StaticBody3D. It is `add_child` plus the count (and the triangles) of the draw item the owner
## budgets under `own`.
func part(node: Node3D) -> void:
	add_child(node)
	if node is MeshInstance3D:
		own_parts += 1
		part_tris += mesh_triangles((node as MeshInstance3D).mesh)


## `part` for a piece of the city's Christmas: its body lets cars through once the set is gone.
func part_xmas(node: Node3D) -> void:
	join_xmas(node)
	part(node)


## `part` for a body that stands only in Zima (an air dome): places.gd `_on_season` gives and takes its layer,
## because a hidden body still stops a car.
func part_winter(body: CollisionObject3D) -> void:
	body.add_to_group(&"winter_set")
	part(body)


## Puts a node into the Christmas set, shown or gone as the set is now. A map without one (a check's
## stand-in) keeps the node as it is.
func join_xmas(node: Node3D) -> void:
	if map != null and map.has_method("join_xmas"):
		map.call("join_xmas", node)


## The city's Christmas stands now: a place that moves its own Christmas people asks here.
func xmas_shown() -> bool:
	return map == null or map.get(&"xmas_shown") != false


## The triangles of every surface of a mesh (indexed or not).
static func mesh_triangles(mesh: Mesh) -> int:
	if mesh == null:
		return 0
	var n := 0
	for s in mesh.get_surface_count():
		var idx: int = mesh.surface_get_array_index_len(s)
		n += (idx if idx > 0 else mesh.surface_get_array_len(s)) / 3
	return n


## Everything the place made: poured and its own parts.
func total_triangles() -> int:
	return poured + part_tris
