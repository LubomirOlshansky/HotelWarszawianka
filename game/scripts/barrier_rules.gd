## Fence v2's baked answer. The palette and offline pass own construction rules.
extends RefCounted

const Solidity := preload("res://scripts/solidity.gd")

const VERSION := 1
const STAMP_KEY := "fence_rule_version"
enum Tier { GHOST, LOW, LIGHT, HEAVY, HAZARD }


static func version(enabled: bool) -> int:
	return VERSION if enabled else 0


static func stamp_matches(stamp: Variant, enabled: bool) -> bool:
	if not stamp is Dictionary:
		return false
	var baked: Variant = (stamp as Dictionary).get(STAMP_KEY, 0)
	return (baked is float or baked is int) and baked == version(enabled)


static func read(line: Dictionary, protected: bool, placed_height := 0.0, placed_style := &"", mapped_posts := false) -> Dictionary:
	var patch: Dictionary = line.get("fv2", {})
	var id := StringName(str(patch.get("ty", line.get("ty", ""))))
	var row := Solidity.look_row(id)
	var tier := int(Tier.get(str(patch.get("bt", row.get("tier", "HEAVY"))), Tier.HEAVY))
	var response := str(patch.get("sc", row.get("sc", "H")))
	if tier != Tier.GHOST and (protected or tier == Tier.HAZARD):
		tier = Tier.HAZARD
		response = "H"
	var break_row := id
	var damage := row
	if response == "S":
		var style := Solidity.type_row(placed_style)
		var placed_row: Variant = style.get("fv2_break_row")
		if mapped_posts:
			placed_row = style.get("fv2_break_row_mapped", placed_row)
		break_row = StringName(str(placed_row if placed_row != null else row.get("break_row", id)))
		damage = Solidity.look_row(break_row)
	return {
		"known": not row.is_empty(), "type": id, "row": row, "tier": tier, "response": response,
		"height": _height([patch.get("bh"), placed_height, line.get("h"), line.get("hs"), row.get("h"), damage.get("h")]),
		"material": str(damage.get("debris", row.get("debris", ""))), "break_row": break_row,
		"hz": str(patch.get("hz", line.get("hz", ""))),
		"g": patch.get("g", line.get("g", [])), "ge": patch.get("ge", line.get("ge", [])),
	}


static func _height(values: Array) -> float:
	for h: Variant in values:
		if (h is float or h is int) and is_finite(float(h)) and float(h) > 0.0:
			return float(h)
	return 0.0
