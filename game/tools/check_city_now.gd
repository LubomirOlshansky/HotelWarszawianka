extends SceneTree
## Wawa-life step 1 (docs/design/wawa-life.md section 5): KEBAB FM's "what is on in the city now",
## headless, without the map:
##   1. city_now.gd `facts` on synthetic clocks: Monday 8:30 has today's coffee rave café (named by
##      its street), a running club and the morning rush; Tuesday 4:00 has nothing; Wednesday 18:00
##      a match; the rave is only hinted on its nights (Friday 23:00, not Tuesday 23:00); Fat
##      Thursday and 11 listopada only through `extra`; no fact twice;
##   2. `pick` never names one of the last said, and gives {} when every fact was said;
##   3. the lines: every tag of CityNow.TAGS has two or more `radio_city` lines made for it, every
##      line is tagged with a known tag, Polish and English, `{what}` where the tag fills it
##      (coffee_rave, run_club) and nowhere else, no real brand (data/brand_denylist.json); a street in
##      `radio_city_where` for every coffee rave café;
##   4. dialogue.gd's `city_line` on its own data: `{what}` filled, the memory capped at
##      CITY_MEMORY, nothing when all are said; `city_facts` from a clock and the two nodes.
## Prints "check_city_now: OK (...)" or the problems (exit 1).
##   godot --headless --path game --script res://tools/check_city_now.gd

const CityNow := preload("res://scripts/city_now.gd")
const Dialogue := preload("res://scripts/dialogue.gd")
const Fakes := preload("res://tools/fakes.gd")
const Storefronts := preload("res://scripts/storefronts.gd")

var problems: Array[String] = []


func _initialize() -> void:
	_run()


func _expect(ok: bool, what: String) -> void:
	if not ok:
		problems.append(what)


func _tags(facts: Array[Dictionary]) -> PackedStringArray:
	var out := PackedStringArray()
	for f: Dictionary in facts:
		out.append(String(f["tag"]))
	return out


func _run() -> void:
	await process_frame
	var digest := PackedStringArray()
	_check_facts(digest)
	_check_pick()
	_check_lines(digest)
	await _check_dialogue(digest)
	if problems.is_empty():
		print("check_city_now: OK (%s)" % "; ".join(digest))
		quit(0)
	else:
		for p in problems:
			print("check_city_now: FAIL: " + p)
		quit(1)


func _check_facts(digest: PackedStringArray) -> void:
	var mon := CityNow.facts(8.5, 1)
	var t := _tags(mon)
	_expect("coffee_rave" in t, "Monday 8:30 names no coffee rave (%s)" % ", ".join(t))
	_expect("run_club" in t, "Monday 8:30 names no running club (%s)" % ", ".join(t))
	_expect("rush" in t, "Monday 8:30 is not the rush hour (%s)" % ", ".join(t))
	for f: Dictionary in mon:
		if f["tag"] == "coffee_rave":
			_expect(String(f.get("where", "")) in CityNow.CAFES, "the coffee rave's café %s has no street" % f.get("where", "?"))
	var ids := {}
	for f: Dictionary in mon:
		_expect(not ids.has(f["id"]), "fact %s twice" % f["id"])
		ids[f["id"]] = true
	_expect(CityNow.facts(4.0, 2).is_empty(), "Tuesday 4:00 is not quiet: %s" % ", ".join(_tags(CityNow.facts(4.0, 2))))
	_expect("match" in _tags(CityNow.facts(18.0, 3)), "Wednesday 18:00 has no match")
	_expect(not "match" in _tags(CityNow.facts(18.0, 2)), "Tuesday 18:00 has a match")
	_expect("rave_hint" in _tags(CityNow.facts(23.0, 5)), "Friday 23:00 has no rave hint")
	_expect(not "rave_hint" in _tags(CityNow.facts(23.0, 2)), "Tuesday 23:00 has a rave hint")
	_expect(not "rush" in _tags(CityNow.facts(8.5, 6)), "Saturday 8:30 is a rush hour")
	_expect(not "fat_thursday" in _tags(CityNow.facts(10.0, 4)), "Fat Thursday without the date")
	_expect("fat_thursday" in _tags(CityNow.facts(10.0, 4, {"fat_thursday": true})), "Fat Thursday not named")
	_expect("independence" in _tags(CityNow.facts(14.0, 3, {"independence": true})), "11 listopada not named")
	# A whole week, every half hour: how often the host has something to name.
	var with := 0
	for d in range(1, 8):
		for k in 48:
			if not CityNow.facts(k * 0.5, d).is_empty():
				with += 1
	digest.append("Monday 8:30: %s" % ", ".join(t))
	digest.append("%d of 336 half hours have news" % with)


func _check_pick() -> void:
	var all: Array[Dictionary] = [CityNow._fact("a", "match"), CityNow._fact("b", "rush"), CityNow._fact("c", "rave_hint")]
	for k in 20:
		var f := CityNow.pick(all, ["a", "b"], k / 20.0)
		_expect(f.get("id", "") == "c", "pick gave %s, not the one fresh fact" % f.get("id", "{}"))
	_expect(CityNow.pick(all, ["a", "b", "c"], 0.5).is_empty(), "pick named a fact already said")
	_expect(CityNow.pick([] as Array[Dictionary], [], 0.5).is_empty(), "pick named something from nothing")


func _check_lines(digest: PackedStringArray) -> void:
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/dialogue.json"))
	# The whole file still parses into groups of [Polish, English] or [Polish, English, {notes}]
	# (audit of #1379: no dialogue check of its own guards the shape), and `_about` names the groups.
	var groups := 0
	for g in d:
		if String(g).begins_with("_"):
			continue
		groups += 1
		_expect(d[g] is Array, "dialogue.json group %s is not a list" % g)
		if not d[g] is Array:
			continue
		for e in d[g]:
			var ok: bool = e is Array and e.size() in [2, 3] and e[0] is String and e[1] is String and (e.size() == 2 or e[2] is Dictionary)
			_expect(ok, "dialogue.json group %s has a malformed line: %s" % [g, str(e).left(60)])
	_expect(String(d.get("_about", "")).contains("radio_city"), "dialogue.json `_about` does not name radio_city")
	digest.append("%d dialogue groups parse" % groups)
	var lines: Array = d.get("radio_city", [])
	_expect(not lines.is_empty(), "dialogue.json has no radio_city group")
	var deny: Array = []
	var dj = JSON.parse_string(FileAccess.get_file_as_string("res://data/brand_denylist.json"))
	if dj is Dictionary:
		for k in dj:
			if dj[k] is Array:
				deny.append_array(dj[k])
	elif dj is Array:
		deny = dj
	var per := {}
	for l: Array in lines:
		_expect(l.size() == 3 and l[2] is Dictionary and l[2].has("only"), "a radio_city line without its tag: %s" % str(l))
		if l.size() < 3 or not (l[2] is Dictionary):
			continue
		var tag := String(l[2].get("only", ""))
		_expect(tag in CityNow.TAGS, "radio_city tag %s is not in CityNow.TAGS" % tag)
		per[tag] = int(per.get(tag, 0)) + 1
		var pl := String(l[0])
		var en := String(l[1])
		_expect(pl != "" and en != "" and pl != en, "radio_city line not Polish with English: %s" % pl)
		var fills := tag in ["coffee_rave", "run_club"]
		_expect(pl.contains("{what}") == fills and en.contains("{what}") == fills, "radio_city %s line and {what}: %s" % [tag, pl])
		for w in deny:
			if w is String and String(w).length() > 2:
				_expect(not pl.to_lower().contains(String(w).to_lower()) and not en.to_lower().contains(String(w).to_lower()), "radio_city names %s" % w)
	for tag: String in CityNow.TAGS:
		_expect(int(per.get(tag, 0)) >= 2, "radio_city has %d lines for %s (2 or more)" % [int(per.get(tag, 0)), tag])
	digest.append("%d lines for %d tags" % [lines.size(), per.size()])
	# The cafés' streets: one line for each of CityNow.CAFES, and every café of the coffee rave there.
	var where := {}
	for l: Array in d.get("radio_city_where", []):
		if l.size() == 3 and l[2] is Dictionary:
			where[String(l[2].get("only", ""))] = true
			_expect(String(l[0]).begins_with("na ") and String(l[1]).begins_with("on "), "radio_city_where reads oddly: %s / %s" % [l[0], l[1]])
	for id: String in CityNow.CAFES:
		_expect(where.has(id), "radio_city_where has no street for %s" % id)
	for id: String in Storefronts.CAFES:
		_expect(id in CityNow.CAFES, "the coffee rave café %s is not in CityNow.CAFES" % id)


func _check_dialogue(digest: PackedStringArray) -> void:
	var dlg := Dialogue.new()
	root.add_child(dlg)
	await process_frame
	var facts: Array[Dictionary] = []
	for k in Dialogue.CITY_MEMORY + 2:
		var f := CityNow._fact("rave:%d" % k, "coffee_rave")
		f["where"] = "coffeechair_hoza"
		facts.append(f)
	var l := dlg.city_line(facts, 0.0)
	_expect(l.size() >= 2 and String(l[0]).contains("na Hożej") and String(l[1]).contains("on Hoża") and not String(l[0]).contains("{what}"), "city_line did not fill {what}: %s" % str(l))
	var short := Dialogue.caption(l, true)
	_expect(short[0] != l[0] and "na Hożej" in short[0] and "on Hoża" in short[1] and not "{what}" in str(short),
			"the short city caption did not name the same café in both languages")
	for k in 10:
		dlg.city_line(facts, 0.0)
	_expect(dlg.city_said.size() <= Dialogue.CITY_MEMORY, "the host's memory grew to %d" % dlg.city_said.size())
	var one: Array[Dictionary] = [CityNow._fact("only", "match")]
	dlg.city_said.clear()
	_expect(not dlg.city_line(one, 0.5).is_empty(), "city_line said nothing about a fresh match")
	_expect(dlg.city_line(one, 0.5).is_empty(), "city_line named the match twice in a row")
	# The memory rule over CITY_MEMORY facts: never the same fact twice in a row, and none of the
	# last CITY_MEMORY again while a fresh one is there.
	dlg.city_said.clear()
	var five: Array[Dictionary] = []
	for k in Dialogue.CITY_MEMORY + 1:
		five.append(CityNow._fact("m:%d" % k, "match"))
	var prev := ""
	for k in 12:
		dlg.city_line(five, float(k % 3) / 3.0)
		var now := String(dlg.city_said.back())
		_expect(now != prev, "the host named %s twice in a row" % now)
		_expect(dlg.city_said.count(now) == 1, "the host named %s again within %d" % [now, Dialogue.CITY_MEMORY])
		prev = now
	# A tag with no line: nothing said, no error, nothing remembered.
	dlg.city_said.clear()
	var odd: Array[Dictionary] = [CityNow._fact("odd", "no_such_tag")]
	_expect(dlg.city_line(odd, 0.5).is_empty(), "city_line said something for a tag with no line")
	_expect(dlg.city_said.is_empty(), "city_line remembered a fact it did not name")
	# city_facts from a clock and the two nodes (a stand-in for each).
	dlg.city_now = Callable()
	dlg.city_clock = func() -> Dictionary: return {"hour": 10.0, "weekday": 4}
	var life := FatLife.new()
	dlg.city_life = life
	_expect("fat_thursday" in _tags(dlg.city_facts()), "city_facts misses the city life's Fat Thursday")
	dlg.city_clock = Callable()
	_expect(dlg.city_facts().is_empty(), "city_facts without a clock is not empty")
	# Build 20 plan v3: a due host line waits out a chase or a scripted moment (context 2, 3) and is
	# said when the game is free again, instead of the ticker dropping it unheard.
	var fr = Fakes.Radio.new()
	fr.station = 0
	dlg.radio = fr
	dlg.host_on = true
	dlg.host_first = -1.0
	dlg._host_next = 0.5
	dlg._host_t = 0.0
	var ctx := [2]
	dlg.host_context = func() -> int: return int(ctx[0])
	dlg._frame(1.0)
	_expect(fr.said.is_empty(), "the host spoke in a chase")
	ctx[0] = 3
	dlg._frame(1.0)
	_expect(fr.said.is_empty(), "the host spoke in a scripted moment")
	ctx[0] = 1
	dlg._frame(1.0)
	_expect(fr.said.size() == 1, "the host did not say his held line once the chase ended (%d said)" % fr.said.size())
	dlg.radio = null
	fr.free()
	digest.append("host line: %s" % String(l[0]).left(48))
	life.free()
	dlg.queue_free()


## The city life node's one field city_facts reads, on Fat Thursday.
class FatLife extends Node:
	var fat_thursday := true
