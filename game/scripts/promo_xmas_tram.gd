class_name PromoXmasTram
extends Node
## The Christmas tram reel (--xmas-tram; F 2026-12-13; reel-only branch, never merged): one tram
## dressed like this year's festive Warsaw tram (PromoPalmWinter.dress_festive: fairy lights and a
## WARSZAWA board) is put on the rails so its middle passes X,Z about T s after the start, running
## the way DX,DZ at V m/s (default 8). With --xmas-follow the free camera (--cam) rides along beside
## it: the camera's point follows the tram's middle, so the city slides past behind the tram.
##
##   --xmas-tram=X,Z,T,DX,DZ[,V]   --xmas-follow[=LEAD]   (LEAD m ahead of the tram's middle, default 0)

const Fleet := preload("res://scripts/tram_fleet.gd")

var _main: Node
var _trams: Object
var _tram: Object
var _at := Vector2.ZERO
var _t := 0.0
var _way := Vector2.ZERO
var _v := 8.0
var _follow := false
var _lead := 0.0
var _placed := false
var _lit_mat: StandardMaterial3D
## The free camera's point minus the tram's mark, kept while riding along (--cam off the rails).
var _off := Vector3.ZERO
var _frames := 0
## --xmas-clear=HALF_W,FROM,TO: hides the tree instances on the camera's side of the rails, within
## HALF_W m of them, from FROM to TO m along the tram's way from its mark (they hid the tram).
var _clear_w := 0.0
var _clear_from := 0.0
var _clear_to := 0.0


## True when this run asks for the reel's tram.
static func wanted() -> bool:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--xmas-tram="):
			return true
	return false


func setup(main: Node, trams: Object) -> void:
	_main = main
	_trams = trams
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--xmas-tram="):
			var p := a.trim_prefix("--xmas-tram=").split(",")
			_at = Vector2(float(p[0]), float(p[1]))
			_t = float(p[2])
			_way = Vector2(float(p[3]), float(p[4])).normalized()
			if p.size() > 5:
				_v = float(p[5])
		elif a.begins_with("--xmas-clear="):
			var q := a.trim_prefix("--xmas-clear=").split(",")
			_clear_w = float(q[0])
			_clear_from = float(q[1])
			_clear_to = float(q[2])
		elif a == "--xmas-follow":
			_follow = true
		elif a.begins_with("--xmas-follow="):
			_follow = true
			_lead = float(a.trim_prefix("--xmas-follow="))
	_lit_mat = StandardMaterial3D.new()
	_lit_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_lit_mat.vertex_color_use_as_albedo = true
	process_priority = -10


## Runs before trams.gd (priority -10): the reel's tram keeps the reel's speed (no platform stop).
func _process(_dt: float) -> void:
	if _trams == null or _trams.trams.size() < 2:
		return
	if not _placed:
		_placed = true
		var c: Vector3 = _main._free_cam_at
		_off = Vector3(c.x - _at.x, c.y, c.z - _at.y)
		_tram = _trams.trams[1]
		PromoPalmWinter.dress_festive(_trams, _tram, _lit_mat)
		var half: float = _trams.length_of(_tram) * 0.5
		var ok: bool = _trams.place_near(_tram, _at, half - _v * _t, _way, _v)
		print("xmas tram: placed %s, passes %s in %.1f s at %.1f m/s" % [ok, _at, _t, _v])
	_tram.v = _v
	_tram.dwell = 0.0
	_frames += 1
	if _clear_w > 0.0 and _frames % 30 == 10 and _frames < 400:
		_clear_trees()
	if _follow:
		var mid: Vector2 = _trams.body_point(_tram, _trams.length_of(_tram) * 0.5) + _way * _lead
		_main._free_cam_at = Vector3(mid.x + _off.x, _off.y, mid.y + _off.z)


## Hides the trees (MultiMesh instances) standing between the camera and the tram's way.
func _clear_trees() -> void:
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	var back := Vector2(cam.global_transform.basis.z.x, cam.global_transform.basis.z.z).normalized()
	var side := Vector2(-_way.y, _way.x)
	if side.dot(back) < 0.0:
		side = -side
	var n := 0
	for node in get_tree().root.find_children("*", "MultiMeshInstance3D", true, false):
		var mmi := node as MultiMeshInstance3D
		if mmi.multimesh == null or mmi.multimesh.transform_format != MultiMesh.TRANSFORM_3D:
			continue
		var mm := mmi.multimesh
		if mm.mesh == null or mm.mesh.get_aabb().size.y < 4.0:
			continue  # trees only (lamps and benches stay)
		for i in mm.instance_count:
			var o := mmi.global_transform * mm.get_instance_transform(i).origin
			var rel := Vector2(o.x, o.z) - _at
			var along := rel.dot(_way)
			var off := rel.dot(side)
			if along > _clear_from and along < _clear_to and off > 1.8 and off < _clear_w:
				var t := mm.get_instance_transform(i)
				if t.basis.determinant() != 0.0:
					mm.set_instance_transform(i, Transform3D(Basis().scaled(Vector3.ZERO), t.origin))
					n += 1
	if n > 0:
		print("xmas tram: hid %d instances" % n)
