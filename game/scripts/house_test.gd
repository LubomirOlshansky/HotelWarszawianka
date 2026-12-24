class_name HouseTest
## TEST BRANCH ONLY, never merged: switches that change how a sector's house pieces are drawn, to find
## why the Nothing Phone 1 leaves one out. `--house-test=a,b`:
##   plain     plain triangles, no index buffer (as before #1881)
##   remake    the same indexed mesh made again on the main thread (a fresh upload)
##   noshadow  the piece casts no shadow
##   nocull    a huge box: never culled by the view, first in the drawing order, a huge range for the sun's shadows
##   order     only the drawing order of `nocull` (sorting_offset)
##   box200    a box 200 m larger on every side
##   range     only the shadow range of `nocull`: one tiny extra piece with a huge box, the houses keep theirs
##   flat      a plain red engine material in place of the building shader
##   hash      prints each piece's box, counts and a hash of the data read back from the GPU

static var modes: PackedStringArray = []


static func apply(root: Node3D) -> void:
	for node: Node in root.find_children("*", "MeshInstance3D", true, false):
		var piece := node as MeshInstance3D
		var made := piece.mesh as ArrayMesh
		var look := piece.material_override as ShaderMaterial
		if made == null or look == null or look.shader == null or not look.shader.resource_path.ends_with("building.gdshader"):
			continue
		if modes.has("hash"):
			var data := made.surface_get_arrays(0)
			var box := made.get_aabb()
			print("house-test: %s box %s %s verts %d indices %d hash %d" % [root.name, box.position.round(), box.size.round(),
					made.surface_get_array_len(0), made.surface_get_array_index_len(0), hash(data)])
		if modes.has("plain") or modes.has("remake"):
			var tool := SurfaceTool.new()
			tool.create_from(made, 0)
			if modes.has("plain"):
				tool.deindex()
			var again := ArrayMesh.new()
			again.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, tool.commit_to_arrays())
			piece.mesh = again
		if modes.has("noshadow"):
			piece.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if modes.has("nocull"):
			piece.custom_aabb = AABB(Vector3(-20000, -500, -20000), Vector3(40000, 1500, 40000))
		if modes.has("order"):
			piece.sorting_offset = 100000.0
		if modes.has("box200"):
			piece.custom_aabb = made.get_aabb().grow(200.0)
		if modes.has("range") and not root.has_node("RangeProbe"):
			var probe := MeshInstance3D.new()
			probe.name = "RangeProbe"
			var bit := BoxMesh.new()
			bit.size = Vector3.ONE * 0.01
			var speck := ArrayMesh.new()
			speck.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, bit.get_mesh_arrays())
			probe.mesh = speck
			probe.position = made.get_aabb().get_center()
			probe.custom_aabb = AABB(Vector3(-20000, -500, -20000), Vector3(40000, 1500, 40000))
			root.add_child(probe)
		if modes.has("flat"):
			var red := StandardMaterial3D.new()
			red.albedo_color = Color.RED
			red.cull_mode = BaseMaterial3D.CULL_DISABLED
			piece.material_override = red
