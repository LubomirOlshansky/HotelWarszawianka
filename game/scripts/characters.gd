class_name Characters
extends RefCounted
## Who is who (F 2026-12-31: "a base of characters, so that it is clear at the missions"): the people of
## data/characters.json, pure. QUESTS shows a chapter's people under IN THIS STORY (quest_book.gd puts
## `cast` on the row, quests_screen.gd draws it), and a friend's ringing phone says who they are with
## `about`. Their faces stay with portraits.gd, which finds them by the name on the screen.
## Checked by check_quest_book.gd (`_people`); the lore for writers is docs/design/characters.md.

const PATH := "res://data/characters.json"

static var _data := {}


static func _all() -> Dictionary:
	if _data.is_empty():
		_data = JSON.parse_string(FileAccess.get_file_as_string(PATH))
	return _data


## Every person's row by id: name, role, about [pl, en] (about only for those who ring), face.
static func people() -> Dictionary:
	return _all()["people"]


## The line on the phone when `id` rings, [pl, en].
static func about(id: String) -> Array:
	return people()[id]["about"]


## The people the player meets in story chapter `chapter`, the caller first ([] for one without a list).
static func cast(chapter: String) -> Array:
	var out: Array = []
	for id: String in (_all()["cast"] as Dictionary).get(chapter, []):
		out.append(people()[id])
	return out
