extends RefCounted
## How much happens in a mission, one to three stars (F 2026-12-25: "rank the quests by how interesting they
## are, and offer the fuller ones more than the ones where you only drive"). The marks and what they mean are
## data/quest_appeal.json; a mission's id there is its questline id or job kind.
##
## Who asks: play_now.gd (what the full map offers, and which is the big poster) and quest_book.gd (the order of
## ZNAJOMI and ZLECENIA). Nothing shows the stars themselves. Pure; check_quest_book.gd asks for a line for every
## mission.

const PATH := "res://data/quest_appeal.json"
## The marks of a line, each 0 to 2, and the sums that make two and three stars.
const MARKS := ["play", "events", "scene"]
const TWO := 3
const THREE := 5

static var _missions: Dictionary = {}


## data/quest_appeal.json's lines, read once ({} when missing).
static func missions() -> Dictionary:
	if _missions.is_empty() and FileAccess.file_exists(PATH):
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH))
		if d is Dictionary:
			_missions = d.get("missions", {})
	return _missions


## Mission `id`'s stars: 3 a lot happens, 2 a twist of its own, 1 mostly driving (also one with no line).
static func stars(id: String) -> int:
	var m: Dictionary = missions().get(id, {})
	var sum := 0
	for k: String in MARKS:
		sum += int(m.get(k, 0))
	return 3 if sum >= THREE else (2 if sum >= TWO else 1)
