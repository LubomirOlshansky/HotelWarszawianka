extends "res://scripts/facade_kit.gd"
## What dresses a shop: the goods in its window, its sign on the wall, the sign that hangs over the pavement and its
## night. Reads game/data/shopfronts.json. The ground floors round them are ground_kit.gd's.

## TEMPORARY lane A preview boxes. Replace this file with lane B's implementation.
static var _preview_trades: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/shopfronts.json"))["trades"]


func kit_shop_trade(trade: String) -> Dictionary:
	return _preview_trades.get(trade, _preview_trades["spozywczy"])


func kit_shop_glass(trade: String, seed: int) -> float:
	match kit_shop_trade(trade)["night"]:
		"early": return M_PAVILION + 0.96875 if seed % 2 else M_PAVILION + 0.875
		"late": return M_PAVILION + 0.875
	return M_PAVILION + (0.90625 if seed % 2 else 0.9375)


func kit_shop_goods(u0: float, u1: float, y0: float, y1: float, v0: float, v1: float, _trade: String, seed: int) -> void:
	var w := (u1 - u0) / 2.0
	for i in 2:
		var x := u0 + w * i
		_kbox(x + w * 0.13, x + w * 0.87, v0 + 0.09, v1 - 0.06, y0,
				lerpf(y0, y1, 0.18 + ((seed + i) % 3) * 0.14), [Color("#b87042"), Color("#cdad70"), Color("#60725d")][i])


func kit_shop_sign(u0: float, u1: float, y0: float, y1: float, _word: String, style: String, paint: Color, ink: Color, open: bool) -> void:
	var v := _face + (0.18 if style == "box" else 0.07)
	if style not in ["letters", "neon"]:
		_kbox(u0, u1, _face, v, y0, y1, paint)
	var w := (u1 - u0) * 0.1
	for i in 6:
		var x := u0 + w * (i + 2)
		_kquad(x, x + w * 0.72, lerpf(y0, y1, 0.23), lerpf(y0, y1, 0.77), v + 0.03, ink, M_LAMP if open else M_STONE)


func kit_shop_blade(u: float, y: float, _kind: String, _word: String, paint: Color, _ink: Color, _open: bool) -> void:
	_kbox(u - 0.08, u + 0.08, _face, _face + 0.95, y - 0.34, y + 0.34, paint)
