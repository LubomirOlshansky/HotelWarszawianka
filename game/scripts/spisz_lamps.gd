extends RefCounted
## Surveyed pole bases. Each row is one musical pair, in screen order.
const PAIRS := [
	Vector4(-1434.4, -20.2, -1425.9, 1.0),
	Vector4(-1406.1, -29.3, -1399.1, -5.5),
	Vector4(-1378.2, -39.3, -1371.8, -17.4),
	Vector4(-1348.2, -48.5, -1341.2, -25.7),
	Vector4(-1318.1, -58.0, -1311.8, -38.1),
	Vector4(-1292.6, -65.2, -1285.4, -43.5),
	Vector4(-1263.2, -75.7, -1256.5, -52.5),
	Vector4(-1234.8, -86.2, -1225.6, -63.6),
	Vector4(-1206.9, -94.5, -1201.5, -75.5),
]


static func pair_at(p: Vector2) -> int:
	if p.x < -1435 or p.x > -1201 or p.y < -95 or p.y > 2:
		return -1
	for j in PAIRS.size():
		var row: Vector4 = PAIRS[j]
		if p == Vector2(row.x, row.y) or p == Vector2(row.z, row.w):
			return j
	return -1


static func _head(x: float, z: float) -> Vector2:
	# Same arm and yaw as the standard lamp in MapBuilder.
	var angle := fposmod(x * 0.37 + z * 0.11, TAU)
	return Vector2(x, z) + Vector2.RIGHT.rotated(-angle) * 1.2


static func bind_pools() -> void:
	for j in PAIRS.size():
		var row: Vector4 = PAIRS[j]
		var a := _head(row.x, row.y)
		var b := _head(row.z, row.w)
		RenderingServer.global_shader_parameter_set("spisz_heads_%d" % j, Vector4(a.x, a.y, b.x, b.y))
