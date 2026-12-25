extends SceneTree
## TRIAL ONLY: triangles of one mesh, by centre and colour.
func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	var m := load(a[0]) as ArrayMesh
	var arr := m.surface_get_arrays(0)
	var v: PackedVector3Array = arr[0]
	var c: PackedColorArray = arr[3]
	var ix: PackedInt32Array = arr[12]
	var f := FileAccess.open(a[1], FileAccess.WRITE)
	for i in range(0, ix.size(), 3):
		var p := (v[ix[i]] + v[ix[i + 1]] + v[ix[i + 2]]) / 3.0
		var s := (v[ix[i + 1]] - v[ix[i]]).cross(v[ix[i + 2]] - v[ix[i]]).length() / 2.0
		f.store_line("%.2f %.2f %.2f %.2f %s" % [p.x, p.y, p.z, s, c[ix[i]].to_html()])
	f.close()
	quit(0)
