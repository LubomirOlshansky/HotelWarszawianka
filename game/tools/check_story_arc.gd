extends SceneTree
## The story "Doba w Warszawie" (story_arc.gd, F 2026-11-26), pure: made-up saves in, chapters out,
## no map, no game. Checks that:
## - data/story_arc.json has the seven chapters in F's order (tajny, tesla, padel, chairs, smola, meet, boat; F 2026-12-10: TESŁO before padel, Smoła before the night meet, the chair race after padel), each
##   with a title and a friend in both languages and a story hour in 0-24;
## - a fresh save has nothing done and chapter 1 next; `qdone_` marks finish a chapter; played out
##   of order, `next_id` is the first one not done; all seven done: no next, header 7/7;
## - chapter 1: the Tajny klient stage 3 finishes it; stage 1 or 2 (under way) does not, even with a
##   job done; a save that never saw it (stage 0) counts the old guide's end or any job;
## - an old save (before qdone_) counts the night meet and the boat by their job counts, never the
##   TESŁO (strangers' tows count there too), padel (paid as "trend") or Smoła (paid as "rave");
## - gold only with `qgold_`; `newly_done` returns each done chapter once and marks it seen;
## - the rows carry the next flag on one chapter only;
## - every chapter but "tajny" is a story_quests.gd questline id (main.gd `stories.add`, or an activity's
##   own `story_def` joined by `add_own`: the chair race), the id its
##   finish marks `qdone_` with.
##   godot --headless --path game --script res://tools/check_story_arc.gd

const StoryArc := preload("res://scripts/story_arc.gd")
const QuestBook := preload("res://scripts/quest_book.gd")

var _problems := 0


func _expect(ok: bool, what: String) -> void:
	if not ok:
		_problems += 1
		print("FAIL: " + what)


func _initialize() -> void:
	var skipped := {"opening_rules": 1, "qskip_tajny": 1, "qskip_boat": 1}
	_expect(StoryArc.next_id(skipped, {"kebab": 2}) == "tesla", "a skipped opening releases Bartek")
	_expect(StoryArc.done_count(skipped, {"kebab": 2}) == 0, "skips never count toward the dedication")
	_expect(not StoryArc.settle_old(skipped, {"boat_race": 1}) and not skipped.has("qdone_boat"),
			"historical inference cannot settle an explicit skip")
	var ids := StoryArc.ids()
	_expect(Array(ids) == ["tajny", "tesla", "padel", "chairs", "smola", "meet", "boat"], "the chapters are %s, not F's seven in order" % ids)
	for c: Dictionary in StoryArc.chapters():
		for k: String in ["title", "friend"]:
			var v: Variant = c.get(k)
			_expect(v is Array and (v as Array).size() == 2 and str(v[0]) != "" and str(v[1]) != "", "%s has no %s in both languages" % [c.get("id"), k])
		var id := str(c.id)
		for field: String in ["sms", "opening", "closing"]:
			if field == "sms" or c.has(field):
				var hook := StoryArc.hook(id, field)
				_expect(hook.size() == 2 and not str(hook[0]).is_empty() and not str(hook[1]).is_empty(),
						"%s has a bilingual %s hook" % [id, field])
		var h := float(c.get("hour", -1.0))
		_expect(h >= 0.0 and h < 24.0, "%s's story hour %.1f is not in 0-24" % [c.get("id"), h])
	# Every chapter but the opening is a questline of story_quests.gd (main.gd `stories.add`), so its
	# finish (activity.gd `finish` -> QuestBook.mark_done) writes `qdone_<the same id>`.
	var main_src := FileAccess.get_file_as_string("res://scripts/main.gd")
	var re := RegEx.create_from_string("stories\\.add\\(\\{\"id\": \"([a-z_]+)\"")
	var defs := re.search_all(main_src).map(func(m: RegExMatch) -> String: return m.get_string(1))
	# The activities that describe their own questline (`story_def`, story_quests.gd `add_own`): their id const.
	var chairs_src := FileAccess.get_file_as_string("res://scripts/chair_race.gd")
	if chairs_src.contains("func story_def") and chairs_src.contains("const STORY_ID := \"chairs\""):
		defs.append("chairs")
	for id in ids:
		_expect(id == StoryArc.TAJNY_KEY or id in defs, "chapter %s is not a questline id in main.gd's stories.add (%s)" % [id, defs])
	_expect(StoryArc.number("chairs") == 4 and StoryArc.number("smola") == 5 and StoryArc.number("meet") == 6 and StoryArc.number("x") == 0, "chapter numbers")
	_expect(is_equal_approx(StoryArc.hour("boat"), 6.5) and StoryArc.hour("x") < 0.0, "story hours")

	# A fresh save.
	var intro := {}
	var jobs := {}
	_expect(StoryArc.done_count(intro, jobs) == 0 and StoryArc.next_id(intro, jobs) == "tajny", "a fresh save is not at chapter 1")
	for seen: Dictionary in [{"tajny_owed": 1}, {"tajny_no": 1}, {"tajny_no": 2}]:
		_expect(StoryArc.next_id(seen, {"kebab": 1}) == "tajny", "a payment skipped an owed chapter")
	_expect(StoryArc.next_id({}, {"kebab": 1}) == "tesla", "legacy payment reopened the opening")
	_expect(StoryArc.next_id({StoryArc.OPENING_RULES: 1}, {"kebab": 1}) == "tajny",
			"a production career cannot get historical credit from its first ordinary payment")
	# Chapter 1 under way: not done, even with a job paid on the way.
	intro["tajny"] = 2
	jobs["kebab"] = 1
	_expect(not StoryArc.is_done("tajny", intro, jobs), "the Tajny klient under way (stage 2) counts as done")
	intro["tajny"] = 3
	_expect(StoryArc.is_done("tajny", intro, jobs) and StoryArc.next_id(intro, jobs) == "tesla", "stage 3 does not finish chapter 1 (chapter 2 is TESŁO since 2026-12-10)")
	# A save that never saw the opening: the old guide's end, or any job.
	_expect(StoryArc.is_done("tajny", {"done": 1}, {}), "the old guide's end does not count chapter 1")
	_expect(StoryArc.is_done("tajny", {}, {"podwozka": 2}), "a job on an old save does not count chapter 1")
	_expect(not StoryArc.is_done("tajny", {}, {}), "an empty old save counts chapter 1")

	# Out of order: the boat first, then the next is still TESŁO.
	intro["qdone_boat"] = 1
	_expect(StoryArc.is_done("boat", intro, jobs) and StoryArc.next_id(intro, jobs) == "tesla", "a chapter played out of order moved the next one")
	_expect(StoryArc.done_count(intro, jobs) == 2, "two chapters done counted %d" % StoryArc.done_count(intro, jobs))
	var rows := StoryArc.rows(intro, jobs)
	var nexts := rows.filter(func(r: Dictionary) -> bool: return bool(r["next"]))
	_expect(rows.size() == 7 and nexts.size() == 1 and str(nexts[0]["id"]) == "tesla", "the rows' next flag")

	# Old saves: job counts for the meet and the boat, never for TESŁO, padel or Smoła; the counts
	# become the qdone_ marks once, on load (`settle_old`, Astra #10: STORY and the call gate read
	# one mark). The meet counts at its end, the drag, never its middle race (Astra #9).
	var old := {"meet_drag": 1, "boat_race": 1, "ev_tow": 3, "trend": 4, "rave": 2}
	var settled := {}
	_expect(not StoryArc.is_done("meet", settled, old), "an old save's job count counts before it is settled")
	_expect(StoryArc.settle_old(settled, old), "an old save's finished meet and boat were not settled")
	_expect(settled.has("qdone_meet") and settled.has("qdone_boat") and settled.size() == 2,
			"settling marked %s (want the meet and the boat only)" % [settled.keys()])
	_expect(QuestBook.is_done(settled, "meet") and QuestBook.is_done(settled, "boat"),
			"the call gate's mark disagrees with STORY on an old save")
	_expect(StoryArc.is_done("meet", settled, old) and StoryArc.is_done("boat", settled, old), "a settled chapter is not done")
	_expect(not StoryArc.settle_old(settled, old), "settling twice wrote again")
	for id in ["tesla", "padel", "smola"]:
		_expect(not StoryArc.is_done(id, settled, old), "an old job count (tow, trend, rave) settled %s" % id)
	var half := {}
	_expect(not StoryArc.settle_old(half, {"meet_race": 1}) and half.is_empty(),
			"the night meet's middle race settled the whole meet (Astra #9)")
	for c: Dictionary in StoryArc.chapters():
		_expect(str(c.get("old_job", "")) != "meet_race", "%s counts done from the meet's middle race" % c["id"])
	var old_win := {StoryArc.TAJNY_KEY: StoryArc.TAJNY_DONE, StoryArc.TAJNY_WON: 1}
	_expect(StoryArc.settle_old(old_win, {}) and StoryArc.is_gold(StoryArc.TAJNY_KEY, old_win),
			"a settled Tajny save with a recorded win gets gold")
	_expect(not StoryArc.settle_old(old_win, {}), "the old Tajny win is backfilled once")
	for silver_or_open: Dictionary in [
		{StoryArc.TAJNY_KEY: StoryArc.TAJNY_DONE},
		{StoryArc.TAJNY_KEY: StoryArc.TAJNY_DONE, StoryArc.TAJNY_WON: 0},
		{StoryArc.TAJNY_KEY: 2, StoryArc.TAJNY_WON: 1},
		{"done": 1, StoryArc.TAJNY_WON: 1},
	]:
		_expect(not StoryArc.settle_old(silver_or_open, {}) and not StoryArc.is_gold(StoryArc.TAJNY_KEY, silver_or_open),
				"no backfill without a settled Tajny race win: %s" % [silver_or_open])

	# Gold and the quiet count.
	_expect(not StoryArc.is_gold("boat", intro), "a finish without a win is gold")
	intro["qgold_boat"] = 1
	_expect(StoryArc.is_gold("boat", intro), "a win is not gold")
	var first := StoryArc.newly_done(intro, jobs)
	_expect(Array(first) == ["tajny", "boat"], "newly done gave %s" % first)
	_expect(StoryArc.newly_done(intro, jobs).is_empty(), "newly done gave a chapter twice")

	# The friends' napkin lines: written once, from chapter 2, every chapter has one.
	var nap := {}
	_expect(not StoryArc.write_napkin(nap, "tajny") and nap.is_empty(), "the opening's line is Kebabulo's own: no write")
	nap[StoryArc.NAPKIN_DUE] = StoryArc.number("padel")
	StoryArc.defer_napkin(nap, "boat")
	_expect(StoryArc.napkin_due(nap) == "padel", "CH-08 the old numbered debt survives and comes before a later one")
	_expect(StoryArc.write_napkin(nap, "padel") and nap.has(StoryArc.NAPKIN_KEY + "padel"), "padel's line is written once")
	_expect(not nap.has(StoryArc.NAPKIN_DUE) and StoryArc.napkin_due(nap) == "boat",
			"CH-08 acknowledging one note keeps the other chapter's debt")
	_expect(StoryArc.write_napkin(nap, "boat") and StoryArc.napkin_due(nap) == "", "CH-08 the second debt can be acknowledged")
	_expect(not StoryArc.write_napkin(nap, "padel"), "and never twice")
	_expect(not StoryArc.write_napkin(nap, "nope") and not nap.has(StoryArc.NAPKIN_KEY + "nope"), "a non-chapter writes nothing")
	for r: Dictionary in StoryArc.rows(intro, jobs):
		_expect(str(r["napkin"][0]) != "" and str(r["napkin"][1]) != "", "%s's row carries its napkin line" % r["id"])

	# All seven.
	for id in ids:
		intro["qdone_" + id] = 1
	var all_done := "%d/%d" % [ids.size(), ids.size()]
	var header := StoryArc.header(intro, jobs)
	_expect(StoryArc.next_id(intro, jobs) == "" and str(header[0]).ends_with(all_done)
			and str(header[1]).ends_with(all_done), "all chapters done: %s" % [header])

	if _problems == 0:
		print("check_story_arc: OK (%d chapters: %s)" % [ids.size(), ", ".join(ids)])
	else:
		print("check_story_arc: %d problems" % _problems)
	quit(1 if _problems > 0 else 0)
