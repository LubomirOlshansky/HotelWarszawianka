extends SceneTree
## The model tracker's site list is current (F, 2026-12-03: one place for what is modelled, which
## must not go stale): every landmark site landmarks.gd finds on the committed map is in
## docs/models/sites.json with the same kind and card name, and the file lists no site the game
## no longer has. tools/model_tracker.py builds docs/models/TRACKER.md and the 3D viewer from that
## file, and its --check (verify step `tracker`) fails when a site has no tracker row, so a new
## model shows up there in the same pull request that builds it.
## When this fails, write the list again and the tracker after it:
##   godot --headless --path game --script res://tools/export_sites.gd -- --list=../docs/models/sites.json
##   python3 -I tools/model_tracker.py
## Prints `check_site_list: OK (N sites)` (exit 0) or the differences (exit 1). Map data only, no terrain.
##   godot --headless --path game --script res://tools/check_site_list.gd

const Landmarks := preload("res://scripts/landmarks.gd")
const Fakes := preload("res://tools/fakes.gd")
const Export := preload("res://tools/export_sites.gd")


func _initialize() -> void:
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://map/centrum.json"))
	var path := ProjectSettings.globalize_path("res://").path_join("../docs/models/sites.json")
	var listed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not data is Dictionary or not listed is Array:
		print("check_site_list: 1 problem\n  map/centrum.json or docs/models/sites.json missing or unreadable")
		quit(1)
		return
	var map := Fakes.BuilderMap.new()
	var bounds: Array = data.get("bounds", [-3200.0, -2200.0, 3200.0, 2200.0])
	map._roof_x0 = float(bounds[0])
	map._roof_z0 = float(bounds[1])
	map._roof_nx = ceili((float(bounds[2]) - float(bounds[0])) / map.ROOF_CELL)
	map._roof_nz = ceili((float(bounds[3]) - float(bounds[1])) / map.ROOF_CELL)
	var live: Array = Export.site_rows(Landmarks.new(map, data))
	map.free()
	var want := {}
	for r: Dictionary in listed:
		want[r["key"]] = r
	var problems: PackedStringArray = []
	var have := {}
	for r: Dictionary in live:
		have[r["key"]] = true
		var w: Dictionary = want.get(r["key"], {})
		if w.is_empty():
			problems.append("site %s (%s) is not in docs/models/sites.json" % [r["key"], r["name"]])
		elif w["kind"] != r["kind"] or w["name"] != r["name"]:
			problems.append("site %s is %s \"%s\" in the game, %s \"%s\" in docs/models/sites.json" % [r["key"], r["kind"], r["name"], w["kind"], w["name"]])
	for k: String in want:
		if not have.has(k):
			problems.append("docs/models/sites.json lists %s, which the game no longer builds" % k)
	if problems.is_empty():
		print("check_site_list: OK (%d sites)" % live.size())
		quit(0)
		return
	print("check_site_list: %d problem(s); write the list again (header of tools/check_site_list.gd)" % problems.size())
	for p in problems.slice(0, 40):
		print("  " + p)
	quit(1)
