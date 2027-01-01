extends RefCounted
## Swaps the mesh of resident city tree batches, keeping their instance data and draws.
## Fences can give a knocked tree's batch a private MultiMesh. Resolve node.multimesh
## at each swap or restore so the copied transforms stay with the batch.

const Tiers := preload("res://scripts/tiers.gd")

const BATCH := &"street_mesh"
const EXIT_SCALE := 1.25


class Batch:
	var canonical: Mesh
	var bounds: AABB
	var kind: StringName
	var near := false


var _batches: Dictionary[MultiMeshInstance3D, Batch] = {}
var _canonical: Dictionary[StringName, Mesh] = {}
var meshes: Dictionary[StringName, Mesh] = {}
var _at := Vector3.INF
var _safe := INF
## Below 0: the view from above. 0: the street shape on every batch, none near.
var _reach := -1.0
var _level := -1
var _limbs := false


## Called only on arrival. The saved bound includes the tree's lean, shader displacement
## and crown extent, so distance to the nearest point of the batch does not depend on its centre.
func register(node: MultiMeshInstance3D, kind: StringName) -> void:
	if kind == &"" or _batches.has(node) or node.multimesh.mesh == null:
		return
	var batch := Batch.new()
	# An unloaded sector can still hold its first MultiMesh after fences gave
	# the live batch a private copy. Recover its shared mesh by kind on arrival.
	if not _canonical.has(kind):
		_canonical[kind] = node.multimesh.mesh
	batch.canonical = _canonical[kind]
	batch.bounds = node.global_transform * node.multimesh.custom_aabb
	batch.kind = kind
	_batches[node] = batch
	node.tree_exiting.connect(_forget.bind(node), CONNECT_ONE_SHOT)
	_apply(node, batch)


## Distance to a box can change by at most the camera movement. Skip the resident batch loop
## until that movement could have crossed one of the thresholds, or the lens policy changes.
func update(at: Vector3, reach: float, level: int, limbs: bool) -> void:
	var changed := reach != _reach or level != _level or limbs != _limbs
	if not changed and (reach <= 0.0 or at == _at or at.distance_squared_to(_at) < _safe * _safe):
		return
	_at = at
	_safe = INF
	_reach = reach
	_level = level
	_limbs = limbs
	for node: MultiMeshInstance3D in _batches:
		_apply(node, _batches[node])


func _apply(node: MultiMeshInstance3D, batch: Batch) -> void:
	var mesh := batch.canonical
	match batch.kind:
		&"broadleaf":
			batch.near = _reach > 0.0 and _in_range(batch)
			if batch.near:
				mesh = meshes[&"near_high" if _level >= Tiers.HIGH else &"near_low"]
			elif _reach >= 0.0:
				mesh = meshes[&"far_limbs" if _limbs else &"far"]
		&"broadleaf_shadow":
			# The same mesh as the crown it stands for: the round one cut saw-teeth into the new crown's faces.
			batch.near = _reach > 0.0 and _in_range(batch)
			if batch.near:
				mesh = meshes[&"near_high" if _level >= Tiers.HIGH else &"near_low"]
			elif _reach >= 0.0:
				# A bare tree then casts its trunk alone. Branches would cost the shadow pass as much as the crowns.
				mesh = meshes[&"far"]
		&"trunk":
			batch.near = _reach > 0.0 and _level > Tiers.LOW and _in_range(batch)
			if batch.near:
				mesh = meshes[&"near_trunk"]
	if node.multimesh.mesh != mesh:
		node.multimesh.mesh = mesh


func _in_range(batch: Batch) -> bool:
	var bounds := batch.bounds
	var distance := _at.distance_to(_at.clamp(bounds.position, bounds.end))
	var near := distance <= _reach * (EXIT_SCALE if batch.near else 1.0)
	_safe = minf(_safe, absf(distance - _reach * (EXIT_SCALE if near else 1.0)))
	return near


## An unloaded sector can still have resources in the loader's cache. Put its shared reference
## back before it leaves so the next registration always sees the canonical mesh.
func _forget(node: MultiMeshInstance3D) -> void:
	var canonical := _batches[node].canonical
	if node.multimesh.mesh != canonical:
		node.multimesh.mesh = canonical
	_batches.erase(node)
