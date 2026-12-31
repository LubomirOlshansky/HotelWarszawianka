extends SceneTree
# scratch: the game with its own flags, the camera set by hand for a picture
var m: Node
var f := 0
var out := ""
var times: Array = []
var pitch := 35.0
var size := 20.0
var yaws: Array = [0.0]
var lift := 0.0
var near := 0
var shots := 0
var busy := false
var over := false
var yaw_off := 0.0
var fwd := 0.0
var side := 0.0
var fly := false

class Cam extends Node:
	var t: SceneTree
	func _process(_d: float) -> void:
		if t.over: t.aim()

func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--zout="): out = a.substr(7)
		if a.begins_with("--zt="): times = Array(a.substr(5).split(",")).map(func(s): return int(s))
		if a.begins_with("--zp="): pitch = float(a.substr(5))
		if a.begins_with("--zs="): size = float(a.substr(5))
		if a.begins_with("--zy="): yaws = Array(a.substr(5).split(",")).map(func(s): return float(s))
		if a.begins_with("--zfwd="): fwd = float(a.substr(7))
		if a == "--zheli": fly = true
		if a.begins_with("--zside="): side = float(a.substr(8))
		if a.begins_with("--zlift="): lift = float(a.substr(8))
		if a.begins_with("--znear="): near = int(a.substr(8))
	m = (load("res://main.tscn") as PackedScene).instantiate()
	root.add_child(m)
	var c := Cam.new()
	c.t = self
	c.process_priority = 100000
	c.process_mode = Node.PROCESS_MODE_ALWAYS
	root.add_child(c)

func aim() -> void:
	var cam: Camera3D = m.cam
	var car: Node3D = m.heli if fly else m.car
	if cam == null or car == null: return
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = size
	var b := Basis.from_euler(Vector3(deg_to_rad(-pitch), car.rotation.y + deg_to_rad(yaw_off), 0))
	var focus := car.global_position + Vector3(0, lift, 0) - car.global_transform.basis.z * fwd + b.x * side
	cam.global_transform = Transform3D(b, focus + b.z * 500.0)

func close() -> int:
	var n := 0
	if m.police != null:
		for u in m.police._units:
			if u.driver != null and Vector2(u.driver.pos.x - m.car.global_position.x, u.driver.pos.z - m.car.global_position.z).length() < 26.0: n += 1
	return n

func _process(_d: float) -> bool:
	f += 1
	if busy: return false
	var due := false
	if near > 0:
		if f % 20 == 0 and f > 120 and m.car != null and close() >= near: due = true
		if f % 100 == 0 and m.police != null: print("f %d close %d car %v near %s" % [f, close(), m.car.global_position, m.police._units.filter(func(u): return u.driver != null).map(func(u): return int(u.driver.pos.distance_to(m.car.global_position)))])
	elif f in times: due = true
	if due: shoot()
	return shots >= (6 if near > 0 else times.size() * yaws.size()) or f > 6000

func shoot() -> void:
	busy = true
	over = true
	paused = true
	for y in yaws:
		yaw_off = y
		for i in 5: await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("%s/f%04d_y%03d.png" % [out, f, int(y)])
		print("shot %d yaw %d" % [f, int(y)])
		shots += 1
	paused = false
	over = false
	busy = false
