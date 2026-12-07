extends RefCounted
## Wawa-life step 1 (F 2026-12-05, docs/design/wawa-life.md section 5): what is on in the city now,
## for KEBAB FM's host to name ("Kawowy rave przed COFFEECHAIR na Hożej"). Pure and static: it only
## asks each happening's owner, whose hours stay its own (packs.gd, fans.gd, rave.gd, crowds.gd);
## what only a live node knows comes in `extra` (city_life.gd's Fat Thursday, event_day.gd's 11
## listopada). It decides nothing about when the host speaks: dialogue.gd does (`_speak`).
##
## A fact is {id, tag, pl, en}: `id` tells two facts apart (the host's memory of what he said),
## `tag` picks the line made for it in data/dialogue.json group `radio_city`, `pl` and `en` fill its
## `{what}` (a club's name; "" when the line names its own place), and `where` (when set) is the
## `radio_city_where` line that fills it instead (a café's street).
## Checked by game/tools/check_city_now.gd (verify step `citynow`).

const Packs := preload("res://scripts/packs.gd")
const Fans := preload("res://scripts/fans.gd")
const Rave := preload("res://scripts/rave.gd")
const Crowds := preload("res://scripts/crowds.gd")

## The coffee rave's cafés (Storefronts.CAFES' ids): each is named by its street in
## data/dialogue.json group `radio_city_where` (the line made for the café's id), so the words stay
## in the data. A café added there needs its line (the check).
const CAFES: Array[String] = ["coffeechair_foksal", "coffeechair_chmielna", "coffeechair_krakowskie",
		"coffeechair_trzech_krzyzy", "coffeechair_hoza"]
## The office crowd's level (Crowds.office_level) from which the host calls it the rush hour.
const RUSH_LEVEL := 0.6
## Every tag a fact can carry: each needs at least one `radio_city` line made for it (the check).
const TAGS: Array[String] = ["coffee_rave", "run_club", "match", "rave_hint", "rush", "fat_thursday", "independence"]


## The public happenings on now at `hour` (0-24) on `weekday` (1 Monday .. 7 Sunday). `extra`:
## {"fat_thursday": bool, "independence": bool, "rain": bool}.
static func facts(hour: float, weekday: int, extra := {}) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var h := fmod(hour + 24.0, 24.0)
	for id: String in Packs.rave_venues(weekday):
		if Packs.rave_count(id, h, weekday) > 0 and id in CAFES:
			var f := _fact("coffee_rave:" + id, "coffee_rave")
			f["where"] = id
			out.append(f)
	for id: String in Packs.RUN_CLUBS:
		var club: Dictionary = Packs.RUN_CLUBS[id]
		if Packs.club_on(club["hours"], h, weekday):
			out.append(_fact("run_club:" + id, "run_club", club["name"], club["name"]))
	if Fans.match_on(h, weekday):
		out.append(_fact("match", "match"))
	if Rave.night_on(h, weekday) or Rave.tease_on(h, weekday):
		out.append(_fact("rave_hint", "rave_hint"))
	if Crowds.office_level(h, weekday, bool(extra.get("rain", false))) >= RUSH_LEVEL and (h < 11.0 or h >= 15.0):
		out.append(_fact("rush:%s" % ("am" if h < 12.0 else "pm"), "rush"))
	if bool(extra.get("fat_thursday", false)):
		out.append(_fact("fat_thursday", "fat_thursday"))
	if bool(extra.get("independence", false)):
		out.append(_fact("independence", "independence"))
	return out


## One of `facts` the host has not named among `said` (ids, the latest last), or {} when he named
## them all. `roll` (0..1) picks among the fresh ones.
static func pick(all: Array[Dictionary], said: Array, roll: float) -> Dictionary:
	var fresh: Array[Dictionary] = []
	for f: Dictionary in all:
		if not said.has(f["id"]):
			fresh.append(f)
	if fresh.is_empty():
		return {}
	return fresh[clampi(int(roll * fresh.size()), 0, fresh.size() - 1)]


static func _fact(id: String, tag: String, pl := "", en := "") -> Dictionary:
	return {"id": id, "tag": tag, "pl": pl, "en": en}
