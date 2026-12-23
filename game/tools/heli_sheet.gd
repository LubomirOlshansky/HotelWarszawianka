extends SceneTree
## The helicopter's two bodies side by side, without a city run: turntable views and the game's own
## angle, by day and at night.
##
##   xvfb-run -a godot --path game --resolution 320x180 --script res://tools/heli_sheet.gd --
##       [--out=PATH.png] [--body=rich|low|both] [--night] [--views=game,above,...] [--tile=640x480] [--ropes]
##
## One row per body, one column per view. `--ropes` hangs a stick where the sling's rope hangs. Needs
## a renderer, never --headless.

const Heli := preload("res://scripts/heli.gd")

## name: [camera yaw, pitch (degrees), height of the picture (m), what it looks at].
const VIEWS := {
	"game": [35.0, -30.0, 11.0, Vector3(0, 1.8, 1.6)],
	"game_front": [215.0, -30.0, 11.0, Vector3(0, 1.8, 1.6)],
	"steep": [35.0, -50.0, 11.0, Vector3(0, 1.8, 1.6)],
	"above": [90.0, -89.0, 11.0, Vector3(0, 1.8, 1.6)],
	"side": [90.0, -4.0, 9.0, Vector3(0, 2.0, 1.9)],
	"front": [180.0, -6.0, 7.0, Vector3(0, 2.2, 0)],
	"nose": [215.0, -18.0, 5.6, Vector3(0, 1.9, -1.2)],
	"tail": [40.0, -20.0, 5.6, Vector3(0, 2.7, 5.6)],
	"back": [0.0, -12.0, 7.0, Vector3(0, 2.2, 0)],
	"under": [50.0, 25.0, 8.0, Vector3(0, 1.4, 0)],
}


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var out := "res://../shots/heli_sheet.png"
	var bodies: Array = [false, true]
	var names := PackedStringArray(VIEWS.keys())
	var tile := Vector2i(640, 480)
	var night := false
	var ropes := false
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out = a.trim_prefix("--out=")
		elif a.begins_with("--body="):
			bodies = {"rich": [true], "low": [false]}.get(a.trim_prefix("--body="), bodies)
		elif a.begins_with("--views="):
			names = a.trim_prefix("--views=").split(",")
		elif a.begins_with("--tile="):
			var p := a.trim_prefix("--tile=").split("x")
			tile = Vector2i(int(p[0]), int(p[1]))
		elif a == "--night":
			night = true
		elif a == "--ropes":
			ropes = true
	var vp := SubViewport.new()
	vp.size = tile
	vp.own_world_3d = true
	vp.msaa_3d = Viewport.MSAA_4X
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	var we := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color("#14162a") if night else Color("#8f979c")
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color("#5a62b8") if night else Color("#c9d2dc")
	e.ambient_light_energy = 0.5
	we.environment = e
	vp.add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-52.0, -35.0, 0.0) if night else Vector3(-50.0, -20.0, 0.0)
	sun.light_color = Color("#8ea2ff") if night else Color("#ffe8c8")
	sun.light_energy = 0.46 if night else 1.25
	sun.shadow_enabled = not night
	vp.add_child(sun)
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.near = 0.1
	cam.far = 200.0
	vp.add_child(cam)
	var sheet := Image.create(tile.x * names.size(), tile.y * bodies.size(), false, Image.FORMAT_RGB8)
	for row in bodies.size():
		var heli := Heli.new()
		vp.add_child(heli)
		heli.set_physics_process(false)
		heli.dress(bodies[row])
		heli.lights = 1.0 if night else 0.0
		heli.searchlight = false
		heli._update_lights(0.0, 0.0, 0.0)
		heli._rotor.rotation.y = 0.5
		heli._shadow.visible = false
		if ropes:
			var rope := MeshInstance3D.new()
			var box := BoxMesh.new()
			box.size = Vector3(0.1, 4.0, 0.1)
			rope.mesh = box
			rope.position.y = 0.2 - 2.0
			heli.add_child(rope)
		print("heli_sheet: %s, %d meshes, %d triangles" % ["rich" if bodies[row] else "low", _count(heli)[0], _count(heli)[1]])
		for col in names.size():
			var v: Array = VIEWS[names[col]]
			cam.size = float(v[2])
			cam.rotation_degrees = Vector3(v[1], v[0], 0.0)
			cam.position = Vector3(v[3]) + cam.basis.z * 60.0
			for i in 2:
				await process_frame
			await RenderingServer.frame_post_draw
			var img := vp.get_texture().get_image()
			img.convert(Image.FORMAT_RGB8)
			sheet.blit_rect(img, Rect2i(Vector2i.ZERO, tile), Vector2i(col * tile.x, row * tile.y))
		heli.free()
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out).get_base_dir())
	sheet.save_png(ProjectSettings.globalize_path(out))
	print("heli_sheet: ", out)
	quit(0)


## Meshes and triangles of the body (not the lights and the shadow).
func _count(heli: Node) -> Array:
	var meshes := 0
	var tris := 0
	for mi: MeshInstance3D in heli._parts.find_children("*", "MeshInstance3D", true, false):
		meshes += 1
		for i in mi.mesh.get_surface_count():
			tris += Heli.Models.arrays_triangles(mi.mesh.surface_get_arrays(i))
	return [meshes, tris]
