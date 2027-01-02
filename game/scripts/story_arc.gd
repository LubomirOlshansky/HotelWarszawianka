extends RefCounted
## The story, "Doba w Warszawie · 24 hours in Warsaw" (F 2026-11-26: "make the story from those 5
## quests ... separate from the garage and the bar, the side jobs to grind, the racing with rivals;
## First steps just bonuses"). The design: docs/design/story-structure.md. Seven chapters, one game
## day, one vehicle each, in data/story_arc.json's order: Tajny klient (Kebabulo, noon), Stanęło
## TESŁO (Bartek, 14:00; before padel since F 2026-12-10: "Kebabulo, then the heli landing close to
## padel, then padel"), Padel na Desce (Kuba, 16:00), Wyścig krzeseł (Aga z IT, 18:00; F
## 2026-12-10: "put the chairs mini game to the story"), Smoła (Mati, 22:00; F 2026-11-27: "a strong
## quest"; before the night meet since F 2026-12-10), Nocny spot (Darek, 23:30), Wiślana Szprotka
## (Szymek, dawn).
##
## First clears follow data order. An earned finish or an explicit skip releases the next friend.
## An earned loss is silver. An earned win is gold.
##
## Pure (no nodes): it reads the save's facts (wallet.gd `intro` and `jobs`), so
## game/tools/check_story_arc.gd tests it with made-up saves.
## - done: `qdone_<id>` (quest_book.gd DONE_KEY, set by activity.gd `finish` since 2026-11-25), the
##   one truth that STORY and the call gate both read; a save older than the marks gets them from
##   the chapter's `old_job` count in `jobs` once, as it loads (`settle_old`, Astra #10). Chapter 1 (the Tajny klient opening):
##   its own stage 3 (tajny_klient.gd STAGE_KEY), or, on a save that never saw it (stage 0, not owed: an
##   older save, or the opening off), the old guide's end (`intro.done`) or any job done.
## - gold: `qgold_<id>` (written by the chapter's result, phase 3).
## - seen: `qseen_<id>`, so a chapter found done on an old save is counted once, quietly.

const LinesFile := preload("res://scripts/lines_file.gd")
const MISSED_KEY := "story_miss"
const RERING_KEY := "qrering_"
const PRESENTED_KEY := "qinvite_"
const STARTED_KEY := "qtried_"
const FLIGHT_HOOK_KEY := "heli_old_town_seen"
const DATA_PATH := "res://data/story_arc.json"
const DONE_KEY := "qdone_"
const SKIP_KEY := "qskip_"
const FAILURES_KEY := "qfail_"
const STALLED_KEY := "qstall_ms_"
const ELIGIBLE_KEY := "qskip_ready_"
const NEW_KEY := "qnew_"
const RUN_KEY := "qrun_"
const GOLD_KEY := "qgold_"
const SEEN_KEY := "qseen_"
## `qnap_<id>`: the chapter's friend has written their line on the napkin (once, at the first finish).
const NAPKIN_KEY := "qnap_"
## Older saves have one numbered debt. New debts follow their chapter ids.
const NAPKIN_DUE := "qnap_due"
const NAPKIN_PENDING := "qnap_due_"
## The opening's id and saved stage and win facts (tajny_klient.gd).
const TAJNY_KEY := "tajny"
const TAJNY_DONE := 3
const TAJNY_WON := "tajny_won"
## tajny_klient.gd OWED_KEY and NO_KEY: the save owes the opening, or Kebabulo already rang. Either
## means the save saw it, so money or a job earned since never counts chapter 1 as done (Astra #2).
const TAJNY_OWED := "tajny_owed"
const TAJNY_NO := "tajny_no"
## Careers governed by the opening contract keep their chapter obligation even after other work pays.
const OPENING_RULES := "opening_rules"

static var _data: Dictionary = {}
static var _ids := PackedStringArray()


## data/story_arc.json, read once ({} when missing).
static func data() -> Dictionary:
	if _data.is_empty() and FileAccess.file_exists(DATA_PATH):
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(DATA_PATH))
		if d is Dictionary:
			_data = d
	return _data


## The chapters in order, with story hours and optional bilingual hook IDs.
static func chapters() -> Array:
	return data().get("chapters", [])


## The chapters' ids in order.
static func ids() -> PackedStringArray:
	if _ids.is_empty():
		for c: Dictionary in chapters():
			_ids.append(str(c["id"]))
	return _ids


## Chapter `id`'s row ({} for an id that is not a chapter).
static func chapter(id: String) -> Dictionary:
	for c: Dictionary in chapters():
		if str(c["id"]) == id:
			return c
	return {}


## Its number from 1 (0 when `id` is not a chapter).
static func number(id: String) -> int:
	return ids().find(id) + 1


## The chapter whose note is still owed ("" when none).
static func napkin_due(intro: Dictionary) -> String:
	var chapters_by_id := ids()
	var legacy := int(intro.get(NAPKIN_DUE, 0))
	for i in range(1, chapters_by_id.size()):
		var id: String = chapters_by_id[i]
		if not intro.has(NAPKIN_KEY + id) and (i + 1 == legacy or intro.has(NAPKIN_PENDING + id)) and str(napkin(id)[0]) != "":
			return id
	return ""


## The chapter's story hour (the hour DALEJ jumps to; -1 for an id that is not a chapter).
static func hour(id: String) -> float:
	var c := chapter(id)
	return float(c["hour"]) if not c.is_empty() else -1.0


## An exposed chapter keeps manual access for the rest of the career.
static func presented(intro: Dictionary, id: String) -> bool:
	return intro.has(PRESENTED_KEY + id)


static func present(wallet: Node, id: String, started := false) -> void:
	if wallet != null and wallet.has_method("mark_story_invitation") and not chapter(id).is_empty():
		wallet.mark_story_invitation(id, started)


static func mark_invitation(intro: Dictionary, id: String, started: bool) -> bool:
	var changed := not presented(intro, id) or (started and not intro.has(STARTED_KEY + id))
	intro[PRESENTED_KEY + id] = 1
	if started:
		intro[STARTED_KEY + id] = 1
	return changed


## Automatic chapter calls only serve the next unfinished, unpresented invitation.
static func may_invite(wallet: Node, id: String) -> bool:
	if id == "" or chapter(id).is_empty() or wallet == null or not ("intro" in wallet):
		return true
	return not presented(wallet.intro, id) and next_id(wallet.intro, wallet.jobs) == id


static var _hooks := {}


static func words(tag: String) -> Array:
	if tag == "":
		return []
	if _hooks.is_empty():
		for line: Array in LinesFile.lines("story_hooks"):
			_hooks[str(line[2]["only"])] = [line[0], line[1]]
	return _hooks.get(tag, [])


static func hook(id: String, key: String, intro := {}) -> Array:
	var tag := str(chapter(id).get(key, ""))
	if id == TAJNY_KEY and int(intro.get("first_win", 0)) == 2 and key in ["opening", "closing"]:
		tag += "_skip"
	return words(tag)


static func prepend(line: Array, body: Array) -> Array:
	return body if line.is_empty() else ["%s\n%s" % [line[0], body[0]], "%s\n%s" % [line[1], body[1]]]


## Chapter `id` was played to its end, from the save's facts (`intro`, `jobs`: wallet.gd's).
static func is_done(id: String, intro: Dictionary, jobs: Dictionary) -> bool:
	if intro.has(DONE_KEY + id):
		return true
	if id == TAJNY_KEY:
		return int(intro.get(TAJNY_KEY, 0)) >= TAJNY_DONE or opening_inferred(intro, jobs)
	return false


## The opening counts as done only because a save that never saw it has a job paid (or the old guide
## finished): nobody played it, so nothing was just finished (`recorded_count`).
static func opening_inferred(intro: Dictionary, jobs: Dictionary) -> bool:
	if intro.has(DONE_KEY + TAJNY_KEY) or int(intro.get(TAJNY_KEY, 0)) > 0 or is_skipped(TAJNY_KEY, intro) \
			or intro.has(OPENING_RULES) or intro.has(TAJNY_OWED) or intro.has(TAJNY_NO):
		return false
	return intro.has("done") or _jobs_total(jobs) > 0


static func is_skipped(id: String, intro: Dictionary) -> bool:
	return int(intro.get(SKIP_KEY + id, 0)) > 0


static func is_cleared(id: String, intro: Dictionary, jobs: Dictionary) -> bool:
	return is_skipped(id, intro) or is_done(id, intro, jobs)


static func clear_attempts(id: String, intro: Dictionary) -> void:
	intro.erase(FAILURES_KEY + id)
	intro.erase(STALLED_KEY + id)
	intro.erase(ELIGIBLE_KEY + id)


## Astra #10: a save older than the `qdone_` marks (2026-11-25) gets them from its job counts: a
## chapter whose `old_job` (story_arc.json) was paid is marked done in `intro`, so STORY and the
## call gate (main.gd `story_closed`, quest_book.gd `is_done`) read the same mark and no friend
## phones about a chapter STORY shows done. The opening gets gold only with a settled stage and
## a recorded race win. wallet.gd `load_save` runs this; true when it wrote a mark.
static func settle_old(intro: Dictionary, jobs: Dictionary) -> bool:
	var marked := false
	if int(intro.get(TAJNY_KEY, 0)) == TAJNY_DONE and int(intro.get(TAJNY_WON, 0)) == 1:
		marked = mark_gold(TAJNY_KEY, intro)
	for c: Dictionary in chapters():
		var old := str(c.get("old_job", ""))
		var id := str(c["id"])
		if old != "" and int(jobs.get(old, 0)) > 0 and not is_skipped(id, intro) and not intro.has(DONE_KEY + id):
			intro[DONE_KEY + id] = 1
			marked = true
	return marked


## Won, not only finished (gold); a finish without it is silver.
static func is_gold(id: String, intro: Dictionary) -> bool:
	return intro.has(GOLD_KEY + id)


## Record a chapter's win. True when this added the gold mark.
static func mark_gold(id: String, intro: Dictionary) -> bool:
	if is_gold(id, intro):
		return false
	intro[GOLD_KEY + id] = 1
	return true


## How many chapters are done.
static func done_count(intro: Dictionary, jobs: Dictionary) -> int:
	var n := 0
	for id in ids():
		if is_done(id, intro, jobs):
			n += 1
	return n


static func cleared_count(intro: Dictionary, jobs: Dictionary) -> int:
	var n := 0
	for id in ids():
		if is_cleared(id, intro, jobs):
			n += 1
	return n


## Chapters played or skipped, without an opening that is only inferred. The next friend's owed call
## (story_quests.gd `owed_tick`) follows this count: an ordinary paid job is not a finished chapter.
static func recorded_count(intro: Dictionary, jobs: Dictionary) -> int:
	return cleared_count(intro, jobs) - int(opening_inferred(intro, jobs))


## The earliest uncleared chapter ("" when all are cleared).
static func next_id(intro: Dictionary, jobs: Dictionary) -> String:
	for id in ids():
		if not is_cleared(id, intro, jobs):
			return id
	return ""


static func admits(id: String, intro: Dictionary, jobs: Dictionary, replaying := false) -> bool:
	if number(id) == 0:
		return not replaying
	return is_cleared(id, intro, jobs) if replaying else next_id(intro, jobs) == id


## The chapter's line on Kebabulo's napkin, in its friend's hand ([pl, en]; ["", ""] for none).
static func napkin(id: String) -> Array:
	return chapter(id).get("napkin", ["", ""])


## Save the next note with the result so closing on its card cannot lose it.
static func defer_napkin(intro: Dictionary, id: String) -> bool:
	var n := number(id)
	if n < 2 or intro.has(NAPKIN_KEY + id) or intro.has(NAPKIN_PENDING + id) or n == int(intro.get(NAPKIN_DUE, 0)) or str(napkin(id)[0]) == "":
		return false
	intro[NAPKIN_PENDING + id] = 1  # the wallet keeps whole numbers in [intro]
	return true


## The chapter's friend writes their line now: true the first time (the save gains `qnap_<id>`, so a
## replay, a gold after a silver, or a later session never writes it again). Chapter 1's line is
## Kebabulo's own, written when he hands the napkin over, so it never asks for a note here.
static func write_napkin(intro: Dictionary, id: String) -> bool:
	if number(id) < 2 or intro.has(NAPKIN_KEY + id) or str(napkin(id)[0]) == "":
		return false
	intro[NAPKIN_KEY + id] = true
	intro.erase(NAPKIN_PENDING + id)
	if int(intro.get(NAPKIN_DUE, 0)) == number(id):
		intro.erase(NAPKIN_DUE)
	return true


## The rows a screen shows: [{id, n, title, friend, hour, done, gold, next, napkin}, ...] in order.
static func rows(intro: Dictionary, jobs: Dictionary) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var nxt := next_id(intro, jobs)
	for c: Dictionary in chapters():
		var id := str(c["id"])
		out.append({"id": id, "n": number(id), "title": c["title"], "friend": c["friend"], "hour": float(c["hour"]),
				"done": is_done(id, intro, jobs), "gold": is_gold(id, intro), "next": id == nxt,
				"skipped": is_skipped(id, intro), "cleared": is_cleared(id, intro, jobs),
				"napkin": napkin(id)})
	return out


## Chapters done but not counted yet (an old save's, or one just finished): marks them seen in
## `intro` and returns their ids, so a caller logs or toasts each once.
static func newly_done(intro: Dictionary, jobs: Dictionary) -> PackedStringArray:
	var out := PackedStringArray()
	for id in ids():
		if is_done(id, intro, jobs) and not intro.has(SEEN_KEY + id):
			intro[SEEN_KEY + id] = 1
			out.append(id)
	return out


## "DOBA W WARSZAWIE 2/5" in [pl, en].
static func header(intro: Dictionary, jobs: Dictionary) -> Array:
	var t: Array = data().get("title", ["DOBA W WARSZAWIE", "24 HOURS IN WARSAW"])
	var n := done_count(intro, jobs)
	var of := chapters().size()
	return ["%s %d/%d" % [t[0], n, of], "%s %d/%d" % [t[1], n, of]]


## Every job counted in `jobs` (wallet.gd's kinds), for chapter 1 on a save that never saw it.
static func _jobs_total(jobs: Dictionary) -> int:
	var n := 0
	for k: Variant in jobs:
		n += int(jobs[k])
	return n
