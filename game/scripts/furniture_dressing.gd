extends "res://scripts/place.gd"
## Verified signs use the common index on both city paths. One pour per support sector
## joins that sector's existing no-shadow dressing mesh.

const Props := preload("res://scripts/props.gd")
const Builder := preload("res://scripts/map_builder.gd")


const SIGN_KIND := "sign.d6"
const FACTORY := "add_road_sign"


static func add_sign(st: SurfaceTool, xf: Transform3D) -> void:
	Props.add_road_sign(st, xf)


func build() -> void:
	var data: Dictionary = ctx.get("data", {})
	if not Builder._has_furniture(data):
		return
	if not Builder.valid_furniture_signs(data):
		push_error("map: invalid pilot sign kind or payload; using legacy signage")
		return
	var signs: Array = data["furniture_signs"]
	var cells := {}
	for i in range(0, signs.size(), 7):
		var at := Vector2(signs[i], signs[i + 1])
		var key := Vector2i(floori(at.x / Builder.INSTANCE_CELL), floori(at.y / Builder.INSTANCE_CELL))
		var y: float = map.ground_height(at.x, at.y)
		var xf := Transform3D(Basis(Vector3.UP, float(signs[i + 2])), Vector3(at.x, y, at.y))
		if not cells.has(key):
			var surface := SurfaceTool.new()
			surface.begin(Mesh.PRIMITIVE_TRIANGLES)
			cells[key] = surface
		var st: SurfaceTool = cells[key]
		add_sign(st, xf)
		count += 1
	for key: Vector2i in cells:
		var st: SurfaceTool = cells[key]
		pour(st, false, "PilotSigns", (Vector2(key) + Vector2(0.5, 0.5)) * Builder.INSTANCE_CELL)
