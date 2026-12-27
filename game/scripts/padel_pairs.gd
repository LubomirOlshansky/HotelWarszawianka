## The five pairs of the padel cup, for both padel games: who they are and how they like to play.
## A pair is a taste, never a level: the level (or the pixel match's own rubber) sets how good the
## rivals are, and a pair leans it to one side. What they say and how they are described is in
## dialogue.json, group "padel_pairs", under `id`.
##
## `players` names the two in the 3D cast (padel3d/cast.gd) and in the pixel atlas (padel_match.gd).
## `d3` is for the 3D simulation (match_sim.gd set_rivals): factors on the level's profile and on the
## shares of the shots it picks. `px` is the same for the pixel one (padel_sim.gd).
extends RefCounted

const PAIRS: Array[Dictionary] = [
	{"id": "hr", "names": ["Kasia", "Tomek"], "players": ["kasia", "tomek"],
		"d3": {"profile": {"aim": 0.75, "read_error": 1.10, "first_fault": 0.7},
			"tastes": {&"slice": 1.8, &"bandeja": 1.6, &"smash": 0.45, &"drop": 0.6}},
		"px": {"pace": 0.92, "err": 1.10, "lob": 1.0, "smash": 0.5, "drop": 0.0}},
	{"id": "brodno", "names": ["Seba", "Mati"], "players": ["seba", "mati"],
		"d3": {"profile": {"read_error": 1.20, "frame_error": 1.25, "speed": 1.04, "aim": 1.1, "first_fault": 1.6},
			"tastes": {&"drive": 1.8, &"smash": 1.9, &"lob": 0.35, &"drop": 0.2, &"slice": 0.4}},
		"px": {"pace": 1.14, "err": 1.35, "lob": 0.4, "smash": 1.5, "drop": 0.0}},
	{"id": "dzialka", "names": ["Pani Halina", "Pan Heniek"], "players": ["halina", "heniek"],
		"d3": {"profile": {"read_error": 0.80, "frame_error": 0.8, "speed": 0.90, "first_fault": 0.4},
			"tastes": {&"lob": 2.4, &"drop": 3.0, &"slice": 1.4, &"smash": 0.5, &"drive": 0.5}},
		"px": {"pace": 0.88, "err": 0.70, "lob": 2.6, "smash": 0.5, "drop": 0.22}},
	{"id": "rolki", "names": ["Oliwka", "Kamerzysta"], "players": ["oliwka", "kamerzysta"],
		"d3": {"profile": {"aim": 1.15, "read_error": 1.05, "speed": 0.97},
			"tastes": {&"smash": 2.2, &"vibora": 1.8, &"bandeja": 0.4, &"drop": 1.6}, "net": true},
		"px": {"pace": 1.05, "err": 1.05, "lob": 0.6, "smash": 1.8, "drop": 0.10, "net": true}},
	{"id": "prezes", "names": ["Prezes", "Pan Zbyszek"], "players": ["prezes", "zbyszek"],
		"d3": {"profile": {"read_error": 0.92, "aim": 1.12, "speed": 1.02}, "tastes": {}},
		"px": {"pace": 1.0, "err": 1.0, "lob": 1.0, "smash": 1.0, "drop": 0.05}},
]
## Prezes and Pan Zbyszek: the cup's final and Kuba's story match.
const FINAL: int = 4


## The pair of a cup round, or of any number: they take turns.
static func pair(index: int) -> Dictionary:
	return PAIRS[posmod(index, PAIRS.size())]


## Where the cup goes after a match: the next round on a win, the same one again on a loss, and
## round one after the final. `cup` is {"round": 0..4, "titles": n}; an empty one is a first visit.
static func after(cup: Dictionary, won: bool) -> Dictionary:
	var at: int = clampi(int(cup.get("round", 0)), 0, FINAL)
	var titles: int = maxi(0, int(cup.get("titles", 0)))
	if won and at == FINAL:
		return {"round": 0, "titles": titles + 1}
	return {"round": at + int(won), "titles": titles}
