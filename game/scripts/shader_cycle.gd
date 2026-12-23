extends Node
## TEST ONLY, never merge: once the city is shown, draws it with one pair of ground and building shaders
## after another, STEP_S each, and writes the pair on the screen and in the log ("CYCLE").

const STEP_S := 14.0
const STEPS: Array[Array] = [
	["", ""],
	["ground_plain", "building_plain"],
	["ground_7c", "building_7c"],
	["ground_fx", "building_d_tables"],
	["ground_d_krtable", "building_g_99tables"],
	["ground_f_alltables", "building_c_both"],
	["ground_a_fx52", "building_a_rooms"],
	["ground_e_nokarowa", "building_fx"],
	["ground_99", "building_99"],
	["ground_7c", "building_7c"],
]
var _label: Label


func _ready() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 128
	add_child(layer)
	_label = Label.new()
	_label.position = Vector2(40.0, 40.0)
	_label.add_theme_font_size_override("font_size", 30)
	_label.add_theme_color_override("font_outline_color", Color.BLACK)
	_label.add_theme_constant_override("outline_size", 10)
	layer.add_child(_label)
	_run()


func _run() -> void:
	var main: Node = null
	while main == null or main.get("map") == null or main.get("building_mat") == null or LoadYield.launch_mark >= 0:
		await get_tree().create_timer(1.0).timeout
		main = get_tree().root.get_node_or_null("Main")
	print("CYCLE city shown, first step in 25 s: tap through the title now")
	_label.text = "CYCLE: starts in 25 s"
	await get_tree().create_timer(25.0).timeout
	var ground: ShaderMaterial = main.map.flat_material
	var building: ShaderMaterial = main.building_mat
	for mat: ShaderMaterial in [ground, building]:
		for n: String in TABLES:
			mat.set_shader_parameter(n, TABLES[n])
	for i in STEPS.size():
		var g: String = STEPS[i][0]
		var b: String = STEPS[i][1]
		print("CYCLE step %d start: %s + %s" % [i, g if g != "" else "as loaded", b if b != "" else "as loaded"])
		if g != "":
			ground.shader = load("res://shaders/cycle/%s.gdshader" % g)
		if b != "":
			building.shader = load("res://shaders/cycle/%s.gdshader" % b)
		_label.text = "CYCLE %d: %s + %s" % [i, g if g != "" else "as loaded", b if b != "" else "as loaded"]
		await get_tree().create_timer(STEP_S - 4.0).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("user://cycle_%d.png" % i)
		print("CYCLE step %d seen: %s, %.1f fps, %s" % [i, _label.text, Engine.get_frames_per_second(), LoadYield.pipelines_line("now")])
		await get_tree().create_timer(4.0).timeout
	print("CYCLE DONE")
	_label.text = "CYCLE DONE"


var TABLES := {
	"KR_LINE": PackedVector4Array([Vector4(-337.6, -934.8, 5.25, 0.00), Vector4(-348.8, -945.9, 5.25, 15.77), Vector4(-356.2, -955.9, 5.25, 28.21), Vector4(-357.3, -958.5, 5.18, 31.03), Vector4(-357.8, -964.1, 4.87, 36.65), Vector4(-356.7, -969.7, 4.70, 42.36), Vector4(-355.6, -972.3, 4.70, 45.18), Vector4(-352.1, -976.7, 4.70, 50.81), Vector4(-349.7, -979.2, 4.70, 54.27), Vector4(-346.9, -981.0, 4.70, 57.60), Vector4(-340.6, -983.2, 4.70, 64.27), Vector4(-337.2, -983.4, 4.70, 67.68), Vector4(-333.6, -982.9, 4.70, 71.31), Vector4(-330.1, -981.8, 4.70, 74.98), Vector4(-327.0, -979.9, 4.70, 78.62), Vector4(-324.3, -977.5, 4.70, 82.23), Vector4(-322.0, -974.8, 4.70, 85.78), Vector4(-303.7, -941.6, 4.83, 123.69), Vector4(-301.4, -938.2, 5.14, 127.79), Vector4(-299.2, -933.5, 5.51, 132.98), Vector4(-298.5, -928.1, 5.60, 138.43), Vector4(-300.0, -921.6, 5.60, 145.10), Vector4(-301.7, -918.5, 5.60, 148.63), Vector4(-305.8, -913.1, 5.60, 155.41), Vector4(-311.5, -907.9, 5.60, 163.13), Vector4(-314.5, -905.8, 5.60, 166.79), Vector4(-318.8, -903.4, 5.60, 171.72), Vector4(-327.0, -900.2, 5.60, 180.52), Vector4(-335.0, -899.3, 5.60, 188.57), Vector4(-341.3, -900.8, 5.31, 195.04), Vector4(-344.1, -902.3, 5.02, 198.22), Vector4(-346.8, -904.0, 4.68, 201.41), Vector4(-349.7, -907.2, 4.20, 205.73), Vector4(-355.8, -916.1, 3.50, -216.52), Vector4(-337.6, -934.8, 3.00, 242.61), Vector4(-325.2, -911.4, 3.00, 269.10), Vector4(-316.1, -889.9, 3.00, 292.44), Vector4(-314.4, -887.3, 3.01, 295.55), Vector4(-312.5, -885.6, 3.01, 298.10), Vector4(-309.8, -884.6, 3.03, 300.98), Vector4(-304.5, -884.5, 3.05, 306.28), Vector4(-299.2, -886.8, 3.09, 312.06), Vector4(-294.0, -890.8, 3.13, 318.62), Vector4(-288.9, -896.2, 3.17, 326.05), Vector4(-286.1, -900.3, 3.19, 331.01), Vector4(-282.9, -907.2, 3.20, -338.62), Vector4(-282.9, -907.2, 3.20, 338.62), Vector4(-288.9, -906.7, 3.12, 344.64), Vector4(-293.6, -907.1, 3.02, 349.35), Vector4(-296.3, -908.2, 3.00, 352.27), Vector4(-312.8, -920.9, 3.00, 373.09), Vector4(-337.6, -934.8, 3.00, -401.52), Vector4(-282.1, -948.6, 5.10, 458.71), Vector4(-279.0, -940.2, 5.10, 467.66), Vector4(-277.9, -934.8, 5.10, 473.18), Vector4(-277.4, -925.5, 5.10, 482.49), Vector4(-279.0, -918.8, 5.10, 489.38), Vector4(-281.6, -913.1, 5.10, 495.64), Vector4(-284.5, -908.2, 5.10, -501.34), Vector4(-334.5, -934.5, 1.50, 557.83), Vector4(-325.8, -925.4, 5.50, 570.42), Vector4(-321.3, -919.4, 8.50, -577.92), Vector4(-316.7, -921.6, 4.20, 583.02), Vector4(-320.4, -918.2, 4.20, 588.04), Vector4(-324.6, -915.6, 4.20, -592.98), Vector4(-287.0, -911.9, 6.80, 630.77), Vector4(-290.7, -906.1, 6.80, 637.65), Vector4(-295.7, -900.1, 6.80, 645.46), Vector4(-301.5, -894.9, 6.80, 653.25), Vector4(-308.0, -890.5, 6.80, 661.10), Vector4(-315.0, -887.1, 6.80, 668.88), Vector4(-320.6, -885.2, 6.80, -674.79)]),
	"WZ_LINE": PackedVector3Array([Vector3(-641.0, -1424.1, 0.0), Vector3(-640.4, -1424.3, 3.4), Vector3(-637.9, -1425.1, 3.4), Vector3(-634.0, -1425.8, 3.4), Vector3(-588.0, -1428.3, 3.4), Vector3(-572.4, -1430.1, 3.4), Vector3(-560.4, -1432.4, 3.4), Vector3(-548.1, -1435.5, 3.4), Vector3(-535.9, -1439.4, 3.4), Vector3(-525.1, -1443.4, 3.4), Vector3(-518.6, -1446.4, 3.4), Vector3(-510.7, -1451.3, 3.4), Vector3(-505.4, -1456.3, 3.4), Vector3(-503.0, -1459.2, 3.4), Vector3(-498.8, -1466.0, 3.4), Vector3(-495.9, -1473.0, 3.4), Vector3(-494.0, -1481.0, 3.4), Vector3(-492.2, -1503.0, 3.4), Vector3(-492.2, -1503.0, -1.0), Vector3(-640.0, -1394.7, 0.0), Vector3(-639.4, -1394.5, 3.2), Vector3(-634.5, -1392.8, 3.2), Vector3(-620.1, -1389.3, 3.2), Vector3(-606.9, -1387.9, 3.2), Vector3(-594.9, -1388.3, 3.2), Vector3(-507.0, -1404.3, 3.2), Vector3(-479.6, -1408.6, 3.2), Vector3(-460.0, -1409.6, 3.2), Vector3(-434.8, -1408.0, 3.2)]),
	"KP_LINE": PackedVector2Array([Vector2(-717.0, -1333.0), Vector2(-696.0, -1279.0), Vector2(-680.0, -1206.0), Vector2(-666.0, -1095.0), Vector2(-650.0, -1041.0), Vector2(-621.0, -973.0), Vector2(-600.0, -922.0), Vector2(-577.0, -867.0), Vector2(-555.0, -812.0), Vector2(-530.0, -752.0), Vector2(-500.0, -673.0), Vector2(-471.0, -600.0), Vector2(-446.0, -534.0), Vector2(-436.0, -493.0), Vector2(-434.0, -465.0)]),
	"HOUSE_A": PackedVector4Array([Vector4(3.6, 3, 2.9, 0), Vector4(4.4, 3.7, 2.8, 0.9), Vector4(3.8, 3.4, 2.5, 0.6), Vector4(3.4, 3.2, 3, 0), Vector4(3.6, 3.2, 2.5, 0.8), Vector4(6.2, 3.6, 2.6, 1.3), Vector4(3, 2.9, 2.6, 0.35), Vector4(3, 2.8, 3, 0), Vector4(2.8, 2.8, 3.2, 0), Vector4(2.8, 2.8, 3.2, 0), Vector4(2.8, 2.8, 2.9, 0), Vector4(3.8, 3.3, 1.5, 0), Vector4(4.2, 3.5, 2.7, 0.3), Vector4(3.6, 3, 3.4, 0), Vector4(4.5, 3.7, 1.5, 0), Vector4(4.5, 4.5, 3.6, 0.5)]),
	"HOUSE_B": PackedVector4Array([Vector4(0.55, 1.15, 0.95, 0.12), Vector4(0.55, 2.1, 0.85, 0.18), Vector4(0.45, 1.9, 0.8, 0.12), Vector4(0.75, 1.5, 0.95, 0), Vector4(0.45, 1.6, 0.8, 0.15), Vector4(0.55, 1.8, 0.9, 0.2), Vector4(0.5, 1.5, 0.9, 0.1), Vector4(0.75, 1.45, 0.9, 0), Vector4(0.8, 1.4, 0.95, 0), Vector4(0.8, 1.4, 0.95, 0), Vector4(0.7, 1.4, 0.95, 0), Vector4(0.7, 1.7, 0.9, 0), Vector4(0.8, 1.6, 0.9, 0.08), Vector4(1, 1.9, 0.3, 0), Vector4(0.7, 2.65, 0.65, 0), Vector4(0.9, 2.6, 1, 0.15)]),
	"HOUSE_C": PackedVector4Array([Vector4(0, 0, 0, 0), Vector4(0.75, 0, 0, 0), Vector4(0.45, 0, 0, 0), Vector4(0.4, 0, 0, 0.15), Vector4(0.7, 0, 0, 0), Vector4(0.9, 0, 0, 0), Vector4(0.1, 0, 0, 0), Vector4(0.3, 0, 0, 0.15), Vector4(0.05, 0, 1, 0.35), Vector4(0.05, 0, 0.1, 0.3), Vector4(0.05, 0, 0.5, 0.45), Vector4(0.9, 1, 0, 0), Vector4(0.9, 0, 0, 0), Vector4(0.4, 0, 0, 0.5), Vector4(0.65, 1, 0, 0), Vector4(0, 0, 0, 0)]),
	"HOUSE_D": PackedVector4Array([Vector4(0.6, 0, 0.34, 0), Vector4(1, 0, 0.34, 0), Vector4(0, 0, 0.32, 0), Vector4(0, 0, 0.34, 0), Vector4(0, 0, 0.34, 0), Vector4(1, 0, 0.34, 0), Vector4(0, 0, 0.34, 1), Vector4(0, 0.1, 0.34, 1), Vector4(0, 0.35, 0.34, 1), Vector4(0, 0, 0.34, 1), Vector4(0, 0.2, 0.34, 1), Vector4(0, 0, 0.42, 2), Vector4(0, 0, 0.42, 2), Vector4(0, 0, 0.34, 2), Vector4(0, 0, 0.42, 2), Vector4(0, 0, 0.2, 1)]),
	"HOUSE_N": PackedVector4Array([Vector4(0, 1, 1, 0), Vector4(0, 1, 0, 0), Vector4(0, 1, 0, 0), Vector4(0, 1, 0, 0), Vector4(0, 0.8, 0, 0), Vector4(0, 1, 0, 0), Vector4(0, 1, 0, 0), Vector4(0, 1, 0, 0), Vector4(0, 0.9, 0, 0), Vector4(0, 1, 0, 0), Vector4(0, 1, 0, 0), Vector4(1, 1, 0, 0), Vector4(1, 1, 0, 0), Vector4(0, 1, 0, 0), Vector4(1, 1, 0, 0), Vector4(1, 0.5, 0, 0)]),
}
